import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/backend_notification_sender_service.dart';

class AppNotificationService extends GetxService {
  AppNotificationService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  static AppNotificationService get to => Get.find<AppNotificationService>();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const String _notificationsCollection = 'notifications';
  static const String _usersCollection = 'users';

  Stream<List<AppNotificationRecord>> watchCurrentUserNotifications() {
    final String uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) {
      return Stream<List<AppNotificationRecord>>.value(
        const <AppNotificationRecord>[],
      );
    }

    return _firestore
        .collection(_notificationsCollection)
        .where('receiverId', isEqualTo: uid)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
      final List<AppNotificationRecord> records = snapshot.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                AppNotificationRecord.fromMap(
              doc.data(),
              id: doc.id,
            ),
          )
          .toList()
        ..sort(
          (AppNotificationRecord a, AppNotificationRecord b) =>
              b.createdAt.compareTo(a.createdAt),
        );
      return records;
    });
  }

  Future<void> markAsRead(String notificationId) async {
    if (notificationId.trim().isEmpty) {
      return;
    }
    await _firestore.collection(_notificationsCollection).doc(notificationId).set(
      <String, dynamic>{
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> notifyJobCardCreated(
    String jobCardId,
    JobCardCreationModel model,
  ) async {
    final _NotificationActor actor = await _currentActor();
    final List<_NotificationRecipient> recipients =
        await _resolveRecipientsForJobCard(model, includeInventoryManagers: false);

    await _createNotifications(
      recipients: recipients,
      actor: actor,
      title: 'New job card assigned',
      body:
          '${model.jobCardNumber.isNotEmpty ? model.jobCardNumber : 'A new job card'} was created for ${_vehicleLabel(model)}.',
      type: 'job_card_created',
      referenceId: jobCardId,
      referenceType: 'job_card',
      metadata: <String, dynamic>{
        'jobCardNumber': model.jobCardNumber,
        'jobCardStatus': model.status,
        'customerName': model.customerName,
        'vehicleNumber': model.vehicleNumber,
      },
    );
  }

  Future<void> notifyJobCardStatusChanged(
    String jobCardId,
    JobCardCreationModel model,
    JobCardStatus status,
  ) async {
    final _NotificationActor actor = await _currentActor();
    final List<_NotificationRecipient> recipients =
        await _resolveStatusChangeRecipients(model, actor: actor);

    await _createNotifications(
      recipients: recipients,
      actor: actor,
      title: 'Job card status updated',
      body:
          '${model.jobCardNumber.isNotEmpty ? model.jobCardNumber : 'The job card'} is now ${status.label.toLowerCase()} for ${_vehicleLabel(model)}.',
      type: 'job_card_status_changed',
      referenceId: jobCardId,
      referenceType: 'job_card',
      metadata: <String, dynamic>{
        'jobCardNumber': model.jobCardNumber,
        'jobCardStatus': status.value,
        'customerName': model.customerName,
        'vehicleNumber': model.vehicleNumber,
      },
    );
  }

  Future<void> notifyPartRequestStatusChanged(
    String jobCardId,
    JobCardCreationModel model,
    JobCardPartRequestStatus status,
  ) async {
    final _NotificationActor actor = await _currentActor();
    final List<_NotificationRecipient> recipients =
        await _resolveRecipientsForJobCard(model, includeInventoryManagers: true);

    await _createNotifications(
      recipients: recipients,
      actor: actor,
      title: status == JobCardPartRequestStatus.approved
          ? 'Part request approved'
          : 'Part request updated',
      body:
          '${model.jobCardNumber.isNotEmpty ? model.jobCardNumber : 'The job card'} part request is ${status.label.toLowerCase()}.',
      type: 'part_request_status_changed',
      referenceId: jobCardId,
      referenceType: 'job_card',
      metadata: <String, dynamic>{
        'jobCardNumber': model.jobCardNumber,
        'partRequestStatus': status.value,
        'customerName': model.customerName,
        'vehicleNumber': model.vehicleNumber,
      },
    );
  }

  Future<void> _createNotifications({
    required List<_NotificationRecipient> recipients,
    required _NotificationActor actor,
    required String title,
    required String body,
    required String type,
    required String referenceId,
    required String referenceType,
    Map<String, dynamic> metadata = const <String, dynamic>{},
  }) async {
    final Set<String> deliveredUserIds = <String>{};
    for (final _NotificationRecipient recipient in recipients) {
      if (recipient.uid.isEmpty ||
          recipient.uid == actor.uid ||
          deliveredUserIds.contains(recipient.uid)) {
        continue;
      }
      deliveredUserIds.add(recipient.uid);

      final DocumentReference<Map<String, dynamic>> docRef =
          _firestore.collection(_notificationsCollection).doc();
      await docRef.set(<String, dynamic>{
        'notificationId': docRef.id,
        'senderId': actor.uid,
        'senderName': actor.name,
        'senderRole': actor.role,
        'receiverId': recipient.uid,
        'receiverName': recipient.name,
        'receiverRole': recipient.role,
        'title': title,
        'body': body,
        'type': type,
        'referenceId': referenceId,
        'referenceType': referenceType,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
        'fcmTargets': recipient.fcmTokens,
        'metadata': metadata,
      });

      await BackendNotificationSenderService.instance.sendToTokens(
        tokens: recipient.fcmTokens,
        title: title,
        body: body,
        data: <String, dynamic>{
          'type': type,
          'referenceId': referenceId,
          'referenceType': referenceType,
          'notificationId': docRef.id,
          ...metadata,
        },
      );
    }
  }

  Future<_NotificationActor> _currentActor() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      return const _NotificationActor(uid: '', name: 'System', role: 'System');
    }

    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await _firestore.collection(_usersCollection).doc(user.uid).get();
    final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
    return _NotificationActor(
      uid: user.uid,
      name: _stringValue(data['displayName']) ??
          _stringValue(data['name']) ??
          user.displayName ??
          user.email ??
          'User',
      role: _normalizeRole(_stringValue(data['role']) ?? ''),
    );
  }

  Future<List<_NotificationRecipient>> _resolveStatusChangeRecipients(
    JobCardCreationModel model, {
    required _NotificationActor actor,
  }) async {
    final _NotificationRecipient? customer =
        await _findCustomerRecipient(model.email);
    final _NotificationRecipient? mechanic =
        await _findMechanicRecipient(model.employeeId, model.mechanicName);

    final Map<String, _NotificationRecipient> recipients =
        <String, _NotificationRecipient>{};
    final String actorRole = actor.role.trim().toLowerCase();

    if (actorRole == AppConstants.customerText.toLowerCase()) {
      if (mechanic != null) {
        recipients[mechanic.uid] = mechanic;
      }
      return recipients.values.toList();
    }

    if (actorRole == AppConstants.mechanicText.toLowerCase()) {
      if (customer != null) {
        recipients[customer.uid] = customer;
      }
      return recipients.values.toList();
    }

    if (customer != null) {
      recipients[customer.uid] = customer;
    }
    if (mechanic != null) {
      recipients[mechanic.uid] = mechanic;
    }

    return recipients.values.toList();
  }

  Future<List<_NotificationRecipient>> _resolveRecipientsForJobCard(
    JobCardCreationModel model, {
    required bool includeInventoryManagers,
  }) async {
    final Map<String, _NotificationRecipient> recipients =
        <String, _NotificationRecipient>{};

    final _NotificationRecipient? customer =
        await _findCustomerRecipient(model.email);
    if (customer != null) {
      recipients[customer.uid] = customer;
    }

    final _NotificationRecipient? mechanic =
        await _findMechanicRecipient(model.employeeId, model.mechanicName);
    if (mechanic != null) {
      recipients[mechanic.uid] = mechanic;
    }

    final _NotificationRecipient? creator = await _findUserById(model.createdBy);
    if (creator != null) {
      recipients[creator.uid] = creator;
    }

    if (includeInventoryManagers) {
      final List<_NotificationRecipient> inventoryManagers =
          await _findUsersByRole(AppConstants.inventoryManagerRoleText);
      for (final _NotificationRecipient recipient in inventoryManagers) {
        recipients[recipient.uid] = recipient;
      }
    }

    return recipients.values.toList();
  }

  Future<_NotificationRecipient?> _findCustomerRecipient(String email) async {
    final String emailKey = _normalizeEmail(email);
    if (emailKey.isEmpty) {
      return null;
    }

    final QuerySnapshot<Map<String, dynamic>> customerSnapshot = await _firestore
        .collection(_usersCollection)
        .where('role', isEqualTo: AppConstants.customerText)
        .where('emailKey', isEqualTo: emailKey)
        .limit(1)
        .get();
    if (customerSnapshot.docs.isNotEmpty) {
      return _recipientFromDoc(customerSnapshot.docs.first);
    }

    final QuerySnapshot<Map<String, dynamic>> anyRoleSnapshot = await _firestore
        .collection(_usersCollection)
        .where('emailKey', isEqualTo: emailKey)
        .limit(1)
        .get();
    if (anyRoleSnapshot.docs.isNotEmpty) {
      return _recipientFromDoc(anyRoleSnapshot.docs.first);
    }

    final QuerySnapshot<Map<String, dynamic>> rawEmailSnapshot = await _firestore
        .collection(_usersCollection)
        .where('email', isEqualTo: email.trim())
        .limit(1)
        .get();
    if (rawEmailSnapshot.docs.isEmpty) {
      return null;
    }
    return _recipientFromDoc(rawEmailSnapshot.docs.first);
  }

  Future<_NotificationRecipient?> _findMechanicRecipient(
    String employeeId,
    String mechanicName,
  ) async {
    final String normalizedEmployeeId = employeeId.trim();
    final String normalizedMechanicName = mechanicName.trim();

    if (normalizedEmployeeId.isNotEmpty) {
      final DocumentSnapshot<Map<String, dynamic>> direct =
          await _firestore.collection(_usersCollection).doc(normalizedEmployeeId).get();
      final Map<String, dynamic>? directData = direct.data();
      if (direct.exists && directData != null) {
        return _recipientFromMap(directData, direct.id);
      }

      final _NotificationRecipient? directByEmail =
          await _findUserByEmail(normalizedEmployeeId);
      if (directByEmail != null) {
        return directByEmail;
      }
    }

    if (normalizedMechanicName.isNotEmpty) {
      final _NotificationRecipient? namedEmailRecipient =
          await _findUserByEmail(normalizedMechanicName);
      if (namedEmailRecipient != null) {
        return namedEmailRecipient;
      }
    }

    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(_usersCollection)
        .where('role', isEqualTo: AppConstants.mechanicText)
        .get();

    final String targetName = normalizedMechanicName.toLowerCase();
    final String targetEmployeeId = normalizedEmployeeId.toLowerCase();
    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in snapshot.docs) {
      final Map<String, dynamic> data = doc.data();
      final String displayName =
          _stringValue(data['displayName'])?.toLowerCase() ?? '';
      final String fallbackName = _stringValue(data['name'])?.toLowerCase() ?? '';
      final String storedEmployeeId = _stringValue(data['employeeId']) ?? '';
      final String storedEmployeeIdLower = storedEmployeeId.toLowerCase();
      final String storedEmail = _normalizeEmail(data['email']);
      final String storedEmailKey = _normalizeEmail(data['emailKey']);
      final bool matchesEmployeeId = targetEmployeeId.isNotEmpty &&
          (storedEmployeeIdLower == targetEmployeeId ||
              storedEmail == targetEmployeeId ||
              storedEmailKey == targetEmployeeId);
      final bool matchesName = targetName.isNotEmpty &&
          (displayName == targetName ||
              fallbackName == targetName ||
              storedEmail == targetName ||
              storedEmailKey == targetName);
      if (matchesEmployeeId || matchesName) {
        return _recipientFromDoc(doc);
      }
    }
    return null;
  }

  Future<_NotificationRecipient?> _findUserByEmail(String email) async {
    final String emailKey = _normalizeEmail(email);
    if (emailKey.isEmpty) {
      return null;
    }

    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(_usersCollection)
        .where('emailKey', isEqualTo: emailKey)
        .limit(1)
        .get();
    if (snapshot.docs.isNotEmpty) {
      return _recipientFromDoc(snapshot.docs.first);
    }

    final QuerySnapshot<Map<String, dynamic>> rawEmailSnapshot = await _firestore
        .collection(_usersCollection)
        .where('email', isEqualTo: email.trim())
        .limit(1)
        .get();
    if (rawEmailSnapshot.docs.isEmpty) {
      return null;
    }
    return _recipientFromDoc(rawEmailSnapshot.docs.first);
  }

  Future<_NotificationRecipient?> _findUserById(String uid) async {
    final String trimmedUid = uid.trim();
    if (trimmedUid.isEmpty) {
      return null;
    }

    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await _firestore.collection(_usersCollection).doc(trimmedUid).get();
    final Map<String, dynamic>? data = snapshot.data();
    if (data == null) {
      return null;
    }
    return _recipientFromMap(data, snapshot.id);
  }

  Future<List<_NotificationRecipient>> _findUsersByRole(String role) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(_usersCollection)
        .where('role', isEqualTo: role)
        .get();
    return snapshot.docs
        .map(_recipientFromDoc)
        .whereType<_NotificationRecipient>()
        .toList();
  }

  _NotificationRecipient? _recipientFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return _recipientFromMap(doc.data(), doc.id);
  }

  _NotificationRecipient? _recipientFromMap(
    Map<String, dynamic> data,
    String documentId,
  ) {
    final String uid = _stringValue(data['uid']) ?? documentId;
    if (uid.isEmpty) {
      return null;
    }

    final List<String> fcmTokens = ((data['fcmTokens'] as List<dynamic>?) ??
            const <dynamic>[])
        .map((dynamic token) => token.toString().trim())
        .where((String token) => token.isNotEmpty)
        .toSet()
        .toList();
    final String latestToken = _stringValue(data['fcmToken']) ?? '';
    if (latestToken.isNotEmpty && !fcmTokens.contains(latestToken)) {
      fcmTokens.add(latestToken);
    }

    return _NotificationRecipient(
      uid: uid,
      name: _stringValue(data['displayName']) ??
          _stringValue(data['name']) ??
          _stringValue(data['email']) ??
          'User',
      role: _normalizeRole(_stringValue(data['role']) ?? ''),
      fcmTokens: fcmTokens,
    );
  }

  String _vehicleLabel(JobCardCreationModel model) {
    if (model.vehicleNumber.trim().isNotEmpty) {
      return model.vehicleNumber.trim();
    }
    if (model.customerName.trim().isNotEmpty) {
      return model.customerName.trim();
    }
    return 'the customer vehicle';
  }

  String _normalizeRole(String role) {
    final String trimmed = role.trim();
    if (trimmed.toLowerCase() == 'receptionnist') {
      return AppConstants.receptionistText;
    }
    return trimmed.isEmpty ? 'User' : trimmed;
  }

  String? _stringValue(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  String _normalizeEmail(dynamic value) {
    if (value is! String) {
      return '';
    }
    return value.trim().toLowerCase();
  }
}

class AppNotificationRecord {
  const AppNotificationRecord({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.referenceId,
    required this.referenceType,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final String referenceId;
  final String referenceType;
  final bool isRead;
  final DateTime createdAt;

  factory AppNotificationRecord.fromMap(
    Map<String, dynamic> json, {
    required String id,
  }) {
    final dynamic createdAtRaw = json['createdAt'];
    DateTime createdAt = DateTime.fromMillisecondsSinceEpoch(0);
    if (createdAtRaw is Timestamp) {
      createdAt = createdAtRaw.toDate();
    } else if (createdAtRaw is DateTime) {
      createdAt = createdAtRaw;
    }

    return AppNotificationRecord(
      id: id,
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      referenceId: (json['referenceId'] ?? '').toString(),
      referenceType: (json['referenceType'] ?? '').toString(),
      isRead: json['isRead'] == true,
      createdAt: createdAt,
    );
  }
}

class _NotificationActor {
  const _NotificationActor({
    required this.uid,
    required this.name,
    required this.role,
  });

  final String uid;
  final String name;
  final String role;
}

class _NotificationRecipient {
  const _NotificationRecipient({
    required this.uid,
    required this.name,
    required this.role,
    required this.fcmTokens,
  });

  final String uid;
  final String name;
  final String role;
  final List<String> fcmTokens;
}

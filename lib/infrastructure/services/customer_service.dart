import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/customer_record_model.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';

class CustomerService extends GetxService {
  static CustomerService get to => Get.find<CustomerService>();

  CustomerService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const String _collection = 'users';

  Stream<List<CustomerRecordModel>> watchCustomers() {
    return _firestore
        .collection(_collection)
        .where('role', isEqualTo: AppConstants.customerText)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    _mapDoc(doc),
              )
              .toList()
            ..sort((CustomerRecordModel a, CustomerRecordModel b) {
              final DateTime aTime = a.updatedAt ?? a.createdAt ?? DateTime(1970);
              final DateTime bTime = b.updatedAt ?? b.createdAt ?? DateTime(1970);
              return bTime.compareTo(aTime);
            }),
        );
  }

  Stream<CustomerRecordModel?> watchCustomerByEmail(String email) {
    final String emailKey = CustomerRecordModel.normalizeEmail(email);
    if (emailKey.isEmpty) {
      return Stream<CustomerRecordModel?>.value(null);
    }

    return _firestore
        .collection(_collection)
        .where('role', isEqualTo: AppConstants.customerText)
        .where('emailKey', isEqualTo: emailKey)
        .limit(1)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
      if (snapshot.docs.isEmpty) {
        return null;
      }
      return _mapDoc(snapshot.docs.first);
    });
  }

  Stream<CustomerRecordModel?> watchCustomerByDocumentId(String documentId) {
    if (documentId.trim().isEmpty) {
      return Stream<CustomerRecordModel?>.value(null);
    }

    return _firestore.collection(_collection).doc(documentId).snapshots().map(
      (DocumentSnapshot<Map<String, dynamic>> snapshot) {
        final Map<String, dynamic>? data = snapshot.data();
        if (data == null) {
          return null;
        }
        if ((data['role'] ?? '').toString().trim() != AppConstants.customerText) {
          return null;
        }
        return CustomerRecordModel.fromJson(
          <String, dynamic>{...data, 'documentId': snapshot.id},
        );
      },
    );
  }

  Future<CustomerRecordModel?> getCustomerByEmail(String email) async {
    final String emailKey = CustomerRecordModel.normalizeEmail(email);
    if (emailKey.isEmpty) {
      return null;
    }

    final QuerySnapshot<Map<String, dynamic>> snapshotByKey = await _firestore
        .collection(_collection)
        .where('role', isEqualTo: AppConstants.customerText)
        .where('emailKey', isEqualTo: emailKey)
        .limit(1)
        .get();
    if (snapshotByKey.docs.isNotEmpty) {
      return _mapDoc(snapshotByKey.docs.first);
    }

    final QuerySnapshot<Map<String, dynamic>> snapshotByEmail =
        await _firestore
            .collection(_collection)
            .where('role', isEqualTo: AppConstants.customerText)
            .where('email', isEqualTo: email.trim())
            .limit(1)
            .get();
    if (snapshotByEmail.docs.isEmpty) {
      return null;
    }
    return _mapDoc(snapshotByEmail.docs.first);
  }

  Future<CustomerRecordModel?> getCustomerByDocumentId(String documentId) async {
    if (documentId.trim().isEmpty) {
      return null;
    }

    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await _firestore.collection(_collection).doc(documentId).get();
    final Map<String, dynamic>? data = snapshot.data();
    if (data == null) {
      return null;
    }
    if ((data['role'] ?? '').toString().trim() != AppConstants.customerText) {
      return null;
    }
    return CustomerRecordModel.fromJson(
      <String, dynamic>{...data, 'documentId': snapshot.id},
    );
  }

  Future<CustomerRecordModel> saveCustomer(
    CustomerRecordModel customer, {
    String previousEmail = '',
    String source = '',
  }) async {
    final String nextEmailKey =
        CustomerRecordModel.normalizeEmail(customer.email);
    final String previousEmailKey =
        CustomerRecordModel.normalizeEmail(previousEmail);

    if (nextEmailKey.isEmpty) {
      throw StateError('Customer email is required.');
    }

    final CustomerRecordModel? existing =
        await getCustomerByEmail(nextEmailKey);
    final CustomerRecordModel? previous =
        previousEmailKey.isNotEmpty && previousEmailKey != nextEmailKey
            ? await getCustomerByEmail(previousEmailKey)
            : null;

    final String targetDocumentId = customer.documentId.trim().isNotEmpty
        ? customer.documentId.trim()
        : customer.linkedUserUid.trim().isNotEmpty
            ? customer.linkedUserUid.trim()
        : (existing?.documentId.isNotEmpty == true
            ? existing!.documentId
            : (previous?.documentId.isNotEmpty == true
                ? previous!.documentId
                : _firestore.collection(_collection).doc().id));

    final DocumentReference<Map<String, dynamic>> targetRef =
        _firestore.collection(_collection).doc(targetDocumentId);
    final DocumentSnapshot<Map<String, dynamic>> targetSnapshot =
        await targetRef.get();
    final Map<String, dynamic> targetData =
        targetSnapshot.data() ?? <String, dynamic>{};

    final CustomerRecordModel? targetExisting = targetData.isEmpty
        ? null
        : CustomerRecordModel.fromJson(
            <String, dynamic>{...targetData, 'documentId': targetDocumentId},
          );

    final CustomerRecordModel seed =
        targetExisting ?? existing ?? previous ?? customer;

    final CustomerRecordModel merged = customer.copyWith(
      documentId: targetDocumentId,
      emailKey: nextEmailKey,
      email: customer.email.trim(),
      name: customer.name.trim().isEmpty ? seed.name : customer.name.trim(),
      mobileNumber: customer.mobileNumber.trim().isEmpty
          ? seed.mobileNumber
          : customer.mobileNumber.trim(),
      alternateMobileNumber: customer.alternateMobileNumber.trim().isEmpty
          ? seed.alternateMobileNumber
          : customer.alternateMobileNumber.trim(),
      address:
          customer.address.trim().isEmpty ? seed.address : customer.address.trim(),
      dateOfBirth: customer.dateOfBirth.trim().isEmpty
          ? seed.dateOfBirth
          : customer.dateOfBirth.trim(),
      gender:
          customer.gender.trim().isEmpty ? seed.gender : customer.gender.trim(),
      vehicleNumber: customer.vehicleNumber.trim().isEmpty
          ? seed.vehicleNumber
          : customer.vehicleNumber.trim(),
      photoUrl: customer.photoUrl.trim().isEmpty
          ? seed.photoUrl
          : customer.photoUrl.trim(),
      bio: customer.bio.trim().isEmpty ? seed.bio : customer.bio.trim(),
      linkedUserUid: customer.linkedUserUid.trim().isEmpty
          ? seed.linkedUserUid
          : customer.linkedUserUid.trim(),
      createdAt: seed.createdAt,
    );

    await targetRef.set(
      <String, dynamic>{
        ...merged.toJson(),
        'uid': merged.linkedUserUid,
        'role': AppConstants.customerText,
        'displayName': merged.name,
        'photoURL': merged.photoUrl,
        'source': source,
        'createdAt': targetData['createdAt'] ?? FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    for (final CustomerRecordModel stale in <CustomerRecordModel?>[
      existing,
      previous,
    ].whereType<CustomerRecordModel>()) {
      if (stale.documentId.isNotEmpty && stale.documentId != targetDocumentId) {
        await _firestore.collection(_collection).doc(stale.documentId).delete();
      }
    }

    return CustomerRecordModel(
      documentId: targetDocumentId,
      emailKey: nextEmailKey,
      email: merged.email,
      name: merged.name,
      mobileNumber: merged.mobileNumber,
      alternateMobileNumber: merged.alternateMobileNumber,
      address: merged.address,
      dateOfBirth: merged.dateOfBirth,
      gender: merged.gender,
      vehicleNumber: merged.vehicleNumber,
      photoUrl: merged.photoUrl,
      bio: merged.bio,
      linkedUserUid: merged.linkedUserUid,
      createdAt: merged.createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Future<CustomerRecordModel> syncProfile({
    required UserProfileData profile,
    String previousEmail = '',
  }) {
    final String linkedUid = profile.uid.isEmpty
        ? (_auth.currentUser?.uid ?? '')
        : profile.uid;

    return saveCustomer(
      CustomerRecordModel(
        documentId: linkedUid,
        emailKey: CustomerRecordModel.normalizeEmail(profile.email),
        email: profile.email.trim(),
        name: profile.name,
        mobileNumber: profile.mobileNumber,
        alternateMobileNumber: '',
        address: profile.address,
        dateOfBirth: profile.dateOfBirth,
        gender: profile.gender,
        vehicleNumber: '',
        photoUrl: profile.photoUrl,
        bio: profile.bio,
        linkedUserUid: linkedUid,
        createdAt: null,
        updatedAt: null,
      ),
      previousEmail: previousEmail,
      source: 'customer_app',
    );
  }

  CustomerRecordModel _mapDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    return CustomerRecordModel.fromJson(
      <String, dynamic>{...doc.data(), 'documentId': doc.id},
    );
  }
}

import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/app_notification_service.dart';
import 'package:garage_hub/infrastructure/services/cloudinary_client.dart';
import 'package:image_picker/image_picker.dart';

class JobCardService {
  JobCardService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    CloudinaryClient? cloudinaryClient,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _cloudinaryClient = cloudinaryClient;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  CloudinaryClient? _cloudinaryClient;

  static const String _collection = 'job_cards';
  static const String _inventoryPartsCollection = 'inventory_parts';
  static const String _defaultStatus = 'job_card_created';

  CloudinaryClient get _resolvedCloudinaryClient =>
      _cloudinaryClient ??= CloudinaryClient();

  Stream<List<JobCardCreationModel>> watchJobCards() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    JobCardCreationModel.fromJson(doc.data(), id: doc.id),
              )
              .toList(),
        );
  }

  Future<List<JobCardCreationModel>> fetchJobCards() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              JobCardCreationModel.fromJson(doc.data(), id: doc.id),
        )
        .toList();
  }

  Future<JobCardCreationModel?> fetchJobCardById(String documentId) async {
    if (documentId.trim().isEmpty) {
      return null;
    }

    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(_collection)
        .doc(documentId)
        .get();
    final Map<String, dynamic>? data = snapshot.data();
    if (data == null) {
      return null;
    }

    return JobCardCreationModel.fromJson(data, id: snapshot.id);
  }

  Future<String> createJobCard(
    JobCardCreationModel model, {
    File? workImageFile,
    Uint8List? workImageBytes,
    String? workImageFileName,
    List<File>? workImageFiles,
    List<Uint8List>? workImageBytesList,
    List<String>? workImageFileNames,
  }) async {
    final DocumentReference<Map<String, dynamic>> docRef = _firestore
        .collection(_collection)
        .doc();

    final List<String> imageUrls = <String>[
      ...model.resolvedWorkRequestedImageUrls,
    ];

    if ((workImageBytesList?.isNotEmpty ?? false) &&
        (workImageFileNames?.isNotEmpty ?? false)) {
      for (int index = 0; index < workImageBytesList!.length; index++) {
        final Uint8List bytes = workImageBytesList[index];
        final String fileName = index < workImageFileNames!.length
            ? workImageFileNames[index]
            : 'job_card_image_$index.jpg';
        final CloudinaryUploadResult upload = await _resolvedCloudinaryClient
            .uploadImageBytes(
              bytes,
              fileName: fileName,
              folderPath: 'job_cards',
              publicId: '${docRef.id}_$index',
            );
        imageUrls.add(upload.secureUrl);
      }
    } else if ((workImageFiles?.isNotEmpty ?? false)) {
      for (int index = 0; index < workImageFiles!.length; index++) {
        final CloudinaryUploadResult upload = await _resolvedCloudinaryClient
            .uploadImage(
              workImageFiles[index],
              folderPath: 'job_cards',
              publicId: '${docRef.id}_$index',
            );
        imageUrls.add(upload.secureUrl);
      }
    } else if (workImageBytes != null && workImageFileName != null) {
      final CloudinaryUploadResult upload = await _resolvedCloudinaryClient
          .uploadImageBytes(
            workImageBytes,
            fileName: workImageFileName,
            folderPath: 'job_cards',
            publicId: docRef.id,
          );
      imageUrls.add(upload.secureUrl);
    } else if (workImageFile != null) {
      final CloudinaryUploadResult upload = await _resolvedCloudinaryClient
          .uploadImage(
            workImageFile,
            folderPath: 'job_cards',
            publicId: docRef.id,
          );
      imageUrls.add(upload.secureUrl);
    }

    final String jobCardNumber = _buildJobCardNumber(docRef.id);

    final String createdBy = _auth.currentUser?.uid ?? '';

    final Map<String, dynamic> data = model.toJson()
      ..addAll(<String, dynamic>{
        'jobCardNumber': jobCardNumber,
        'status': model.status.isEmpty ? _defaultStatus : model.status,
        'partRequestStatus': model.partRequestStatus.isEmpty
            ? JobCardPartRequestStatus.none.value
            : model.partRequestStatus,
        'workRequestedImageUrl': imageUrls.isEmpty ? '' : imageUrls.first,
        'workRequestedImageUrls': imageUrls,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': createdBy,
      });

    await docRef.set(data);
    if (Get.isRegistered<AppNotificationService>()) {
      await Get.find<AppNotificationService>().notifyJobCardCreated(
        docRef.id,
        JobCardCreationModel.fromJson(<String, dynamic>{
          ...data,
        }, id: docRef.id),
      );
    }
    return docRef.id;
  }

  Future<void> updateJobCardStatus(
    String documentId,
    JobCardStatus status, {
    List<String>? declineReasons,
  }) async {
    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentReference<Map<String, dynamic>> docRef = _firestore
          .collection(_collection)
          .doc(documentId);
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await transaction
          .get(docRef);
      final Map<String, dynamic>? data = snapshot.data();
      if (data == null) {
        throw StateError('Job card not found.');
      }

      final JobCardCreationModel model = JobCardCreationModel.fromJson(
        data,
        id: snapshot.id,
      );
      final Map<String, dynamic> updateData = <String, dynamic>{
        'status': status.value,
        'completedAt': status == JobCardStatus.completed
            ? FieldValue.serverTimestamp()
            : FieldValue.delete(),
        'paymentStatus': status == JobCardStatus.completed
            ? 'unpaid'
            : FieldValue.delete(),
        'paymentMethod': FieldValue.delete(),
        'paymentUpdatedAt': status == JobCardStatus.completed
            ? FieldValue.serverTimestamp()
            : FieldValue.delete(),
        'declineReasons': status == JobCardStatus.estimationDeclined
            ? (declineReasons ?? <String>[])
            : FieldValue.delete(),
      };

      _appendStoppedTimerIfNeeded(
        model,
        nextStatus: status,
        updateData: updateData,
      );

      transaction.update(docRef, updateData);
    });
    if (Get.isRegistered<AppNotificationService>()) {
      final JobCardCreationModel? model = await _fetchJobCard(documentId);
      if (model != null) {
        await Get.find<AppNotificationService>().notifyJobCardStatusChanged(
          documentId,
          model,
          status,
        );
      }
    }
  }

  Future<void> updatePaymentDetails(
    String documentId, {
    required String paymentStatus,
    String paymentMethod = '',
  }) async {
    final String normalizedStatus = paymentStatus.trim().toLowerCase();
    await _firestore.collection(_collection).doc(documentId).update(
      <String, dynamic>{
        'paymentStatus': normalizedStatus.isEmpty ? 'unpaid' : normalizedStatus,
        'paymentMethod': paymentMethod.trim(),
        'paymentUpdatedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  Future<void> startDiagnosisTimer(String documentId) async {
    await _startTimer(
      documentId,
      status: JobCardStatus.diagnosisStarted,
      timerType: 'diagnosis',
    );
  }

  Future<void> stopDiagnosisTimer(String documentId) async {
    await _stopTimer(documentId, timerType: 'diagnosis');
  }

  Future<void> startRepairTimer(String documentId) async {
    await _startTimer(
      documentId,
      status: JobCardStatus.workInProgress,
      timerType: 'repair',
    );
  }

  Future<void> stopRepairTimer(String documentId) async {
    await _stopTimer(documentId, timerType: 'repair');
  }

  Future<void> updateJobCardNotes(
    String documentId,
    List<JobCardNote> notes,
  ) async {
    await _firestore.collection(_collection).doc(documentId).update(
      <String, dynamic>{
        'notes': notes.map((JobCardNote note) => note.toJson()).toList(),
      },
    );
  }

  Future<void> updateJobCardOrderPriorities(
    Map<String, int> orderPriorities,
  ) async {
    if (orderPriorities.isEmpty) {
      return;
    }

    final WriteBatch batch = _firestore.batch();
    orderPriorities.forEach((String documentId, int priority) {
      final DocumentReference<Map<String, dynamic>> docRef = _firestore
          .collection(_collection)
          .doc(documentId);
      batch.update(docRef, <String, dynamic>{
        'orderPriority': priority,
        'pinnedPriority': FieldValue.delete(),
      });
    });
    await batch.commit();
  }

  Future<void> updateJobCardCanvasPosition(
    String documentId, {
    required double x,
    required double y,
  }) async {
    await _firestore.collection(_collection).doc(documentId).update(
      <String, dynamic>{'canvasPositionX': x, 'canvasPositionY': y},
    );
  }

  Future<void> updateJobCardCanvasLayout(
    Map<String, Map<String, num>> layoutByDocumentId,
  ) async {
    if (layoutByDocumentId.isEmpty) {
      return;
    }

    final WriteBatch batch = _firestore.batch();
    layoutByDocumentId.forEach((String documentId, Map<String, num> layout) {
      final DocumentReference<Map<String, dynamic>> docRef = _firestore
          .collection(_collection)
          .doc(documentId);
      batch.update(docRef, <String, dynamic>{
        'canvasPositionX': layout['x'],
        'canvasPositionY': layout['y'],
        if (layout['orderPriority'] != null)
          'orderPriority': layout['orderPriority'],
      });
    });
    await batch.commit();
  }

  Future<void> updateSuggestedRepair(
    String documentId, {
    required String recommendedService,
    required String recommendationReason,
    required String laborCost,
    required String partsCost,
    required String partName,
    required String partCode,
    required String quantityRequired,
    required String partPrice,
  }) async {
    await _firestore
        .collection(_collection)
        .doc(documentId)
        .update(<String, dynamic>{
          'recommendedService': recommendedService.trim(),
          'recommendationReason': recommendationReason.trim(),
          'laborCost': laborCost.trim(),
          'partsCost': partsCost.trim(),
          'partName': partName.trim(),
          'partCode': partCode.trim(),
          'quantityRequired': quantityRequired.trim(),
          'partPrice': partPrice.trim(),
        });
  }

  Future<void> updatePartRequestStatus(
    String documentId,
    JobCardPartRequestStatus status,
  ) async {
    await _firestore.collection(_collection).doc(documentId).update(
      <String, dynamic>{'partRequestStatus': status.value},
    );
    if (Get.isRegistered<AppNotificationService>()) {
      final JobCardCreationModel? model = await _fetchJobCard(documentId);
      if (model != null) {
        await Get.find<AppNotificationService>().notifyPartRequestStatusChanged(
          documentId,
          model,
          status,
        );
      }
    }
  }

  Future<void> submitPartRequest(String documentId) async {
    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentReference<Map<String, dynamic>> docRef = _firestore
          .collection(_collection)
          .doc(documentId);
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await transaction
          .get(docRef);
      final Map<String, dynamic>? data = snapshot.data();
      if (data == null) {
        throw StateError('Job card not found.');
      }

      final JobCardCreationModel model = JobCardCreationModel.fromJson(
        data,
        id: snapshot.id,
      );
      final String partName = model.partName.trim();
      final int quantityRequired = _parseWholeNumber(model.quantityRequired);
      if (partName.isEmpty) {
        throw StateError('Part name is required before sending the request.');
      }
      if (quantityRequired <= 0) {
        throw StateError('Quantity required must be greater than zero.');
      }

      transaction.update(docRef, <String, dynamic>{
        'partRequestStatus': JobCardPartRequestStatus.requested.value,
        'partRequestedAt': FieldValue.serverTimestamp(),
        'partApprovedAt': FieldValue.delete(),
        'inventoryPartId': FieldValue.delete(),
        'issuedQuantity': 0,
        'stockAvailableBeforeIssue': 0,
        'stockAvailableAfterIssue': 0,
      });
    });
    if (Get.isRegistered<AppNotificationService>()) {
      final JobCardCreationModel? model = await _fetchJobCard(documentId);
      if (model != null) {
        await Get.find<AppNotificationService>().notifyPartRequestStatusChanged(
          documentId,
          model,
          JobCardPartRequestStatus.requested,
        );
      }
    }
  }

  Future<PartApprovalResult> approvePartRequest(String documentId) async {
    final DocumentSnapshot<Map<String, dynamic>> jobCardSnapshot =
        await _firestore.collection(_collection).doc(documentId).get();
    final Map<String, dynamic>? jobCardData = jobCardSnapshot.data();
    if (jobCardData == null) {
      throw StateError('Job card not found.');
    }

    final JobCardCreationModel model = JobCardCreationModel.fromJson(
      jobCardData,
      id: jobCardSnapshot.id,
    );
    final int requestedQuantity = _parseWholeNumber(model.quantityRequired);
    if (requestedQuantity <= 0) {
      throw StateError('Requested quantity must be greater than zero.');
    }
    if (model.partRequestStatusEnum != JobCardPartRequestStatus.requested) {
      throw StateError('Only requested parts can be approved.');
    }

    final QueryDocumentSnapshot<Map<String, dynamic>>? matchedPart =
        await _findMatchingPart(
          partCode: model.partCode,
          partName: model.partName,
        );
    if (matchedPart == null) {
      throw StateError('Matching inventory part was not found.');
    }

    final DocumentReference<Map<String, dynamic>> partRef =
        matchedPart.reference;
    final DocumentReference<Map<String, dynamic>> jobRef = _firestore
        .collection(_collection)
        .doc(documentId);

    final PartApprovalResult result = await _firestore.runTransaction((
      Transaction transaction,
    ) async {
      final DocumentSnapshot<Map<String, dynamic>> freshJobSnapshot =
          await transaction.get(jobRef);
      final DocumentSnapshot<Map<String, dynamic>> freshPartSnapshot =
          await transaction.get(partRef);

      final Map<String, dynamic>? freshJobData = freshJobSnapshot.data();
      final Map<String, dynamic>? freshPartData = freshPartSnapshot.data();
      if (freshJobData == null) {
        throw StateError('Job card not found.');
      }
      if (freshPartData == null) {
        throw StateError('Inventory part not found.');
      }

      final JobCardCreationModel freshModel = JobCardCreationModel.fromJson(
        freshJobData,
        id: freshJobSnapshot.id,
      );
      final int freshRequestedQuantity = _parseWholeNumber(
        freshModel.quantityRequired,
      );
      final int stockBefore = _parseWholeNumber(freshPartData['stockQuantity']);
      final String resolvedPartName =
          freshPartData['partName']?.toString().trim().isNotEmpty == true
          ? freshPartData['partName'].toString().trim()
          : freshModel.partName.trim();
      final String resolvedPartCode =
          freshPartData['code']?.toString().trim().isNotEmpty == true
          ? freshPartData['code'].toString().trim()
          : freshModel.partCode.trim();

      if (freshModel.partRequestStatusEnum !=
          JobCardPartRequestStatus.requested) {
        throw StateError('Part request was already processed.');
      }
      if (freshRequestedQuantity <= 0) {
        throw StateError('Requested quantity must be greater than zero.');
      }
      if (stockBefore < freshRequestedQuantity) {
        throw StateError(
          'Only $stockBefore unit${stockBefore == 1 ? '' : 's'} available for $resolvedPartName.',
        );
      }

      final int stockAfter = stockBefore - freshRequestedQuantity;
      transaction.update(partRef, <String, dynamic>{
        'stockQuantity': stockAfter,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.update(jobRef, <String, dynamic>{
        'partRequestStatus': JobCardPartRequestStatus.approved.value,
        'inventoryPartId': partRef.id,
        'partCode': resolvedPartCode,
        'partName': resolvedPartName,
        'issuedQuantity': freshRequestedQuantity,
        'stockAvailableBeforeIssue': stockBefore,
        'stockAvailableAfterIssue': stockAfter,
        'partApprovedAt': FieldValue.serverTimestamp(),
      });

      return PartApprovalResult(
        partId: partRef.id,
        partName: resolvedPartName,
        partCode: resolvedPartCode,
        requestedQuantity: freshRequestedQuantity,
        stockBefore: stockBefore,
        stockAfter: stockAfter,
      );
    });

    if (Get.isRegistered<AppNotificationService>()) {
      final JobCardCreationModel? updatedModel = await _fetchJobCard(
        documentId,
      );
      if (updatedModel != null) {
        await Get.find<AppNotificationService>().notifyPartRequestStatusChanged(
          documentId,
          updatedModel,
          JobCardPartRequestStatus.approved,
        );
      }
    }

    return result;
  }

  Future<void> addJobCardImage(String documentId, XFile image) async {
    final Uint8List imageBytes = await image.readAsBytes();
    final CloudinaryUploadResult upload = await _resolvedCloudinaryClient
        .uploadImageBytes(
          imageBytes,
          fileName: image.name.isNotEmpty ? image.name : 'job_card_image.jpg',
          folderPath: 'job_cards',
          publicId: '${documentId}_${DateTime.now().millisecondsSinceEpoch}',
        );

    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(_collection)
        .doc(documentId)
        .get();
    if (!snapshot.exists || snapshot.data() == null) {
      throw StateError('Job card not found.');
    }

    final JobCardCreationModel model = JobCardCreationModel.fromJson(
      snapshot.data()!,
      id: snapshot.id,
    );
    final List<JobCardNote> notes = List<JobCardNote>.from(model.notes)
      ..insert(
        0,
        JobCardNote(
          note: '',
          imagePath: upload.secureUrl,
          createdLabel: 'Just now',
        ),
      );

    await updateJobCardNotes(documentId, notes);
  }

  String _buildJobCardNumber(String docId) {
    final String trimmed = docId
        .replaceAll(RegExp('[^A-Za-z0-9]'), '')
        .toUpperCase();
    final String shortId = trimmed.length >= 5
        ? trimmed.substring(0, 5)
        : trimmed;
    return 'JC-$shortId';
  }

  Future<JobCardCreationModel?> _fetchJobCard(String documentId) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(_collection)
        .doc(documentId)
        .get();
    final Map<String, dynamic>? data = snapshot.data();
    if (data == null) {
      return null;
    }
    return JobCardCreationModel.fromJson(data, id: snapshot.id);
  }

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?> _findMatchingPart({
    required String partCode,
    required String partName,
  }) async {
    final String normalizedCode = partCode.trim();
    if (normalizedCode.isNotEmpty) {
      final QuerySnapshot<Map<String, dynamic>> codeSnapshot = await _firestore
          .collection(_inventoryPartsCollection)
          .where('code', isEqualTo: normalizedCode)
          .limit(1)
          .get();
      if (codeSnapshot.docs.isNotEmpty) {
        return codeSnapshot.docs.first;
      }
    }

    final String normalizedName = partName.trim();
    if (normalizedName.isNotEmpty) {
      final QuerySnapshot<Map<String, dynamic>> nameSnapshot = await _firestore
          .collection(_inventoryPartsCollection)
          .where('partName', isEqualTo: normalizedName)
          .limit(1)
          .get();
      if (nameSnapshot.docs.isNotEmpty) {
        return nameSnapshot.docs.first;
      }
    }

    if (normalizedCode.isEmpty && normalizedName.isEmpty) {
      return null;
    }

    final QuerySnapshot<Map<String, dynamic>> inventorySnapshot =
        await _firestore.collection(_inventoryPartsCollection).get();
    final String loweredCode = normalizedCode.toLowerCase();
    final String loweredName = normalizedName.toLowerCase();

    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
        in inventorySnapshot.docs) {
      final Map<String, dynamic> data = doc.data();
      final String candidateCode =
          data['code']?.toString().trim().toLowerCase() ?? '';
      final String candidateName =
          data['partName']?.toString().trim().toLowerCase() ?? '';
      if (loweredCode.isNotEmpty && candidateCode == loweredCode) {
        return doc;
      }
      if (loweredName.isNotEmpty && candidateName == loweredName) {
        return doc;
      }
    }
    return null;
  }

  int _parseWholeNumber(dynamic value) {
    final String normalized =
        value?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    return int.tryParse(normalized) ?? 0;
  }

  Future<void> _startTimer(
    String documentId, {
    required JobCardStatus status,
    required String timerType,
  }) async {
    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentReference<Map<String, dynamic>> docRef = _firestore
          .collection(_collection)
          .doc(documentId);
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await transaction
          .get(docRef);
      final Map<String, dynamic>? data = snapshot.data();
      if (data == null) {
        throw StateError('Job card not found.');
      }

      final JobCardCreationModel model = JobCardCreationModel.fromJson(
        data,
        id: snapshot.id,
      );
      if (model.activeTimerType == timerType &&
          model.activeTimerStartedAt != null) {
        return;
      }

      final Map<String, dynamic> updateData = <String, dynamic>{
        'status': status.value,
        'activeTimerType': timerType,
        'activeTimerStartedAt': FieldValue.serverTimestamp(),
      };
      _appendStoppedTimerIfSwitching(
        model,
        nextTimerType: timerType,
        updateData: updateData,
      );
      transaction.update(docRef, updateData);
    });
  }

  Future<void> _stopTimer(
    String documentId, {
    required String timerType,
  }) async {
    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentReference<Map<String, dynamic>> docRef = _firestore
          .collection(_collection)
          .doc(documentId);
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await transaction
          .get(docRef);
      final Map<String, dynamic>? data = snapshot.data();
      if (data == null) {
        throw StateError('Job card not found.');
      }

      final JobCardCreationModel model = JobCardCreationModel.fromJson(
        data,
        id: snapshot.id,
      );
      if (model.activeTimerType != timerType ||
          model.activeTimerStartedAt == null) {
        transaction.update(docRef, <String, dynamic>{
          'activeTimerType': FieldValue.delete(),
          'activeTimerStartedAt': FieldValue.delete(),
        });
        return;
      }

      final Map<String, dynamic> updateData = <String, dynamic>{};
      _appendElapsedDuration(
        model,
        timerType: timerType,
        updateData: updateData,
      );
      updateData['activeTimerType'] = FieldValue.delete();
      updateData['activeTimerStartedAt'] = FieldValue.delete();
      transaction.update(docRef, updateData);
    });
  }

  void _appendStoppedTimerIfNeeded(
    JobCardCreationModel model, {
    required JobCardStatus nextStatus,
    required Map<String, dynamic> updateData,
  }) {
    if (model.activeTimerType == 'diagnosis' &&
        nextStatus != JobCardStatus.diagnosisStarted) {
      _appendElapsedDuration(
        model,
        timerType: 'diagnosis',
        updateData: updateData,
      );
      updateData['activeTimerType'] = FieldValue.delete();
      updateData['activeTimerStartedAt'] = FieldValue.delete();
    }

    if (model.activeTimerType == 'repair' &&
        nextStatus != JobCardStatus.workInProgress) {
      _appendElapsedDuration(
        model,
        timerType: 'repair',
        updateData: updateData,
      );
      updateData['activeTimerType'] = FieldValue.delete();
      updateData['activeTimerStartedAt'] = FieldValue.delete();
    }
  }

  void _appendStoppedTimerIfSwitching(
    JobCardCreationModel model, {
    required String nextTimerType,
    required Map<String, dynamic> updateData,
  }) {
    if (model.activeTimerType.isEmpty ||
        model.activeTimerType == nextTimerType) {
      return;
    }
    _appendElapsedDuration(
      model,
      timerType: model.activeTimerType,
      updateData: updateData,
    );
  }

  void _appendElapsedDuration(
    JobCardCreationModel model, {
    required String timerType,
    required Map<String, dynamic> updateData,
  }) {
    final DateTime? startedAt = model.activeTimerStartedAt;
    if (startedAt == null) {
      return;
    }
    final int elapsedSeconds = DateTime.now()
        .difference(startedAt)
        .inSeconds
        .clamp(0, 1 << 31);
    if (timerType == 'diagnosis') {
      updateData['diagnosisDurationSeconds'] =
          model.diagnosisDurationSeconds + elapsedSeconds;
    } else if (timerType == 'repair') {
      updateData['repairDurationSeconds'] =
          model.repairDurationSeconds + elapsedSeconds;
    }
  }
}

class PartApprovalResult {
  const PartApprovalResult({
    required this.partId,
    required this.partName,
    required this.partCode,
    required this.requestedQuantity,
    required this.stockBefore,
    required this.stockAfter,
  });

  final String partId;
  final String partName;
  final String partCode;
  final int requestedQuantity;
  final int stockBefore;
  final int stockAfter;
}

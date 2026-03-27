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
       _cloudinaryClient = cloudinaryClient ?? CloudinaryClient();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final CloudinaryClient _cloudinaryClient;

  static const String _collection = 'job_cards';
  static const String _defaultStatus = 'job_card_created';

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
  }) async {
    final DocumentReference<Map<String, dynamic>> docRef = _firestore
        .collection(_collection)
        .doc();

    String imageUrl = model.workRequestedImageUrl;
    if (workImageBytes != null && workImageFileName != null) {
      final CloudinaryUploadResult upload = await _cloudinaryClient
          .uploadImageBytes(
            workImageBytes,
            fileName: workImageFileName,
            folderPath: 'job_cards',
            publicId: docRef.id,
          );
      imageUrl = upload.secureUrl;
    } else if (workImageFile != null) {
      final CloudinaryUploadResult upload = await _cloudinaryClient.uploadImage(
        workImageFile,
        folderPath: 'job_cards',
        publicId: docRef.id,
      );
      imageUrl = upload.secureUrl;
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
        'workRequestedImageUrl': imageUrl,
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
    JobCardStatus status,
  ) async {
    await _firestore.collection(_collection).doc(documentId).update(
      <String, dynamic>{'status': status.value},
    );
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
      <String, dynamic>{
        'canvasPositionX': x,
        'canvasPositionY': y,
      },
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

  Future<void> addJobCardImage(String documentId, XFile image) async {
    final Uint8List imageBytes = await image.readAsBytes();
    final CloudinaryUploadResult upload = await _cloudinaryClient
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
}

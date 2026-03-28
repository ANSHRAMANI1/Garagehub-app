import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/models/inventory_record_models.dart';
import 'package:garage_hub/infrastructure/services/cloudinary_client.dart';

class InventoryService extends GetxService {
  static InventoryService get to => Get.find<InventoryService>();

  InventoryService({
    FirebaseFirestore? firestore,
    CloudinaryClient? cloudinaryClient,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _cloudinaryClient = cloudinaryClient ?? CloudinaryClient();

  final FirebaseFirestore _firestore;
  final CloudinaryClient _cloudinaryClient;

  static const String _partsCollection = 'inventory_parts';
  static const String _vendorsCollection = 'inventory_vendors';
  static const String _purchaseOrdersCollection = 'inventory_pos';

  Stream<List<PartRecordModel>> watchParts() {
    return _firestore
        .collection(_partsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    PartRecordModel.fromJson(
                  <String, dynamic>{...doc.data(), 'documentId': doc.id},
                ),
              )
              .toList(),
        );
  }

  Stream<List<VendorRecordModel>> watchVendors() {
    return _firestore
        .collection(_vendorsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    VendorRecordModel.fromJson(
                  <String, dynamic>{...doc.data(), 'documentId': doc.id},
                ),
              )
              .toList(),
        );
  }

  Stream<List<PurchaseOrderRecordModel>> watchPurchaseOrders() {
    return _firestore
        .collection(_purchaseOrdersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    PurchaseOrderRecordModel.fromJson(
                  <String, dynamic>{...doc.data(), 'documentId': doc.id},
                ),
              )
              .toList(),
        );
  }

  Future<PartRecordModel> savePart(
    PartRecordModel part, {
    File? imageFile,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    final DocumentReference<Map<String, dynamic>> docRef = part
            .documentId
            .trim()
            .isNotEmpty
        ? _firestore.collection(_partsCollection).doc(part.documentId.trim())
        : _firestore.collection(_partsCollection).doc();
    final DocumentSnapshot<Map<String, dynamic>> existingSnapshot =
        await docRef.get();

    String imageUrl = part.imageUrl.trim();
    if (imageBytes != null && imageFileName != null) {
      final CloudinaryUploadResult upload =
          await _cloudinaryClient.uploadImageBytes(
        imageBytes,
        fileName: imageFileName,
        folderPath: 'inventory_parts',
        publicId: docRef.id,
      );
      imageUrl = upload.secureUrl;
    } else if (imageFile != null) {
      final CloudinaryUploadResult upload = await _cloudinaryClient.uploadImage(
        imageFile,
        folderPath: 'inventory_parts',
        publicId: docRef.id,
      );
      imageUrl = upload.secureUrl;
    }

    await docRef.set(
      <String, dynamic>{
        ...part
            .copyWith(documentId: docRef.id, imageUrl: imageUrl)
            .toJson(),
        'createdAt': existingSnapshot.data()?['createdAt'] ??
            FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    return part.copyWith(
      documentId: docRef.id,
      imageUrl: imageUrl,
      updatedAt: DateTime.now(),
    );
  }

  Future<VendorRecordModel> saveVendor(
    VendorRecordModel vendor, {
    File? logoFile,
    Uint8List? logoBytes,
    String? logoFileName,
  }) async {
    final DocumentReference<Map<String, dynamic>> docRef = vendor
            .documentId
            .trim()
            .isNotEmpty
        ? _firestore.collection(_vendorsCollection).doc(vendor.documentId.trim())
        : _firestore.collection(_vendorsCollection).doc();
    final DocumentSnapshot<Map<String, dynamic>> existingSnapshot =
        await docRef.get();

    String logoUrl = vendor.logoUrl.trim();
    if (logoBytes != null && logoFileName != null) {
      final CloudinaryUploadResult upload =
          await _cloudinaryClient.uploadImageBytes(
        logoBytes,
        fileName: logoFileName,
        folderPath: 'inventory_vendors',
        publicId: docRef.id,
      );
      logoUrl = upload.secureUrl;
    } else if (logoFile != null) {
      final CloudinaryUploadResult upload = await _cloudinaryClient.uploadImage(
        logoFile,
        folderPath: 'inventory_vendors',
        publicId: docRef.id,
      );
      logoUrl = upload.secureUrl;
    }

    await docRef.set(
      <String, dynamic>{
        ...vendor
            .copyWith(documentId: docRef.id, logoUrl: logoUrl)
            .toJson(),
        'createdAt': existingSnapshot.data()?['createdAt'] ??
            FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    return vendor.copyWith(
      documentId: docRef.id,
      logoUrl: logoUrl,
      updatedAt: DateTime.now(),
    );
  }

  Future<PurchaseOrderRecordModel> savePurchaseOrder(
    PurchaseOrderRecordModel purchaseOrder,
  ) async {
    final DocumentReference<Map<String, dynamic>> docRef = purchaseOrder
            .documentId
            .trim()
            .isNotEmpty
        ? _firestore
            .collection(_purchaseOrdersCollection)
            .doc(purchaseOrder.documentId.trim())
        : _firestore.collection(_purchaseOrdersCollection).doc();
    final DocumentSnapshot<Map<String, dynamic>> existingSnapshot =
        await docRef.get();

    await docRef.set(
      <String, dynamic>{
        ...purchaseOrder.copyWith(documentId: docRef.id).toJson(),
        'createdAt': existingSnapshot.data()?['createdAt'] ??
            FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    return purchaseOrder.copyWith(
      documentId: docRef.id,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> deletePart(String documentId) async {
    final String trimmedId = documentId.trim();
    if (trimmedId.isEmpty) {
      return;
    }
    await _firestore.collection(_partsCollection).doc(trimmedId).delete();
  }

  Future<void> deleteVendor(String documentId) async {
    final String trimmedId = documentId.trim();
    if (trimmedId.isEmpty) {
      return;
    }
    await _firestore.collection(_vendorsCollection).doc(trimmedId).delete();
  }
}

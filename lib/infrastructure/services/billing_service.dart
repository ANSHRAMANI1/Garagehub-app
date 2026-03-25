import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/models/billing_estimate_model.dart';

class BillingService extends GetxService {
  static BillingService get to => Get.find<BillingService>();

  BillingService({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String _collection = 'billing_estimates';

  Stream<List<BillingEstimateModel>> watchEstimates() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    BillingEstimateModel.fromJson(
                  doc.data(),
                  documentId: doc.id,
                ),
              )
              .toList(),
        );
  }

  Future<BillingEstimateModel> createEstimate(BillingEstimateModel estimate) async {
    final DocumentReference<Map<String, dynamic>> docRef =
        _firestore.collection(_collection).doc();
    final String estimateId = _buildEstimateId(docRef.id);

    await docRef.set(
      <String, dynamic>{
        ...estimate.copyWith(id: estimateId).toJson(),
        'createdAt': FieldValue.serverTimestamp(),
      },
    );

    return estimate.copyWith(id: estimateId);
  }

  String _buildEstimateId(String docId) {
    final String trimmed =
        docId.replaceAll(RegExp('[^A-Za-z0-9]'), '').toUpperCase();
    final String shortId = trimmed.length >= 5 ? trimmed.substring(0, 5) : trimmed;
    return 'EST-$shortId';
  }
}

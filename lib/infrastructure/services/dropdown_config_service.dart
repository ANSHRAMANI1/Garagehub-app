import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/models/dropdown_config_model.dart';

class DropdownConfigService extends GetxService {
  static DropdownConfigService get to => Get.find<DropdownConfigService>();

  DropdownConfigService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String _collection = 'app_settings';
  static const String _documentId = 'dropdown_options';

  final Rx<DropdownConfigModel> _config =
      DropdownConfigModel.defaults().obs;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _configSubscription;

  DropdownConfigModel get currentConfig => _config.value;

  Stream<DropdownConfigModel> watchConfig() => _config.stream;

  List<String> optionsFor(String key) => currentConfig.optionsFor(key);

  List<String> get vehicleTypeOptions =>
      optionsFor(DropdownConfigField.vehicleTypes);

  List<String> get fuelTypeOptions =>
      optionsFor(DropdownConfigField.fuelTypes);

  List<String> get serviceTypeOptions =>
      optionsFor(DropdownConfigField.serviceTypes);

  List<String> get partCategoryOptions =>
      optionsFor(DropdownConfigField.partCategories);

  List<String> get manufacturerOptions =>
      optionsFor(DropdownConfigField.manufacturerNames);

  @override
  void onInit() {
    super.onInit();
    _listenToRemoteConfig();
  }

  @override
  void onClose() {
    _configSubscription?.cancel();
    super.onClose();
  }

  Future<void> saveConfig(DropdownConfigModel config) async {
    final DropdownConfigModel normalized = config.normalized();
    await _firestore.collection(_collection).doc(_documentId).set(<String, dynamic>{
      ...normalized.toJson(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _applyConfig(normalized);
  }

  void _listenToRemoteConfig() {
    _configSubscription?.cancel();
    _configSubscription = _firestore
        .collection(_collection)
        .doc(_documentId)
        .snapshots()
        .listen((DocumentSnapshot<Map<String, dynamic>> snapshot) async {
          final DropdownConfigModel nextConfig =
              DropdownConfigModel.fromJson(snapshot.data()).normalized();
          await _applyConfig(nextConfig);
        }, onError: (Object error) {
          log('DropdownConfigService remote listen failed: $error');
        });
  }

  Future<void> _applyConfig(DropdownConfigModel config) async {
    _config.value = config;
  }
}

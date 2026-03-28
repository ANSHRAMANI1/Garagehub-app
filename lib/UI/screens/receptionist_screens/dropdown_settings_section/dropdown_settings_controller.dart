import 'dart:async';

import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/models/dropdown_config_model.dart';
import 'package:garage_hub/infrastructure/services/dropdown_config_service.dart';

class DropdownSettingsController extends GetxController {
  final DropdownConfigService _dropdownConfigService = DropdownConfigService.to;

  StreamSubscription<DropdownConfigModel>? _configSubscription;

  DropdownConfigModel editableConfig = DropdownConfigModel.defaults();
  bool isSaving = false;

  @override
  void onInit() {
    super.onInit();
    editableConfig = _dropdownConfigService.currentConfig;
    _configSubscription = _dropdownConfigService.watchConfig().listen((
      DropdownConfigModel config,
    ) {
      editableConfig = config;
      update();
    });
  }

  @override
  void onClose() {
    _configSubscription?.cancel();
    super.onClose();
  }

  List<String> optionsFor(String key) => editableConfig.optionsFor(key);

  void addOrUpdateOption(
    String key,
    String value, {
    String? previousValue,
  }) {
    final List<String> nextItems = optionsFor(key);
    if (previousValue != null) {
      nextItems.removeWhere(
        (String item) => item.toLowerCase() == previousValue.trim().toLowerCase(),
      );
    }
    nextItems.add(value);
    editableConfig = editableConfig.copyWithOptionList(key, nextItems);
    update();
  }

  void removeOption(String key, String value) {
    final List<String> nextItems = optionsFor(key)
      ..removeWhere(
        (String item) => item.toLowerCase() == value.trim().toLowerCase(),
      );
    editableConfig = editableConfig.copyWithOptionList(key, nextItems);
    update();
  }

  Future<bool> saveChanges() async {
    if (isSaving) {
      return false;
    }
    isSaving = true;
    update();

    try {
      await _dropdownConfigService.saveConfig(editableConfig);
      return true;
    } finally {
      isSaving = false;
      update();
    }
  }
}

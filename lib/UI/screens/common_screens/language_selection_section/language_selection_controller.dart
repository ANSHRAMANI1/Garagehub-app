import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/models/language_option.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// LANGUAGE SELECTION CONTROLLER
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class LanguageSelectionController extends GetxController {
  // ── Singleton accessor ──
  static LanguageSelectionController get to =>
      Get.isRegistered<LanguageSelectionController>()
      ? Get.find<LanguageSelectionController>()
      : Get.put(LanguageSelectionController());

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  Variables
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  bool isLoading = false;

  /// Currently selected language name
  String selectedLanguageId = defaultLanguageOptions.first.id;

  /// Search field text
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  Language Data
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  final List<LanguageOption> allLanguages = defaultLanguageOptions;

  /// Filtered list based on search query
  List<LanguageOption> get filteredLanguages {
    if (searchQuery.isEmpty) return allLanguages;
    return allLanguages
        .where(
          (LanguageOption lang) =>
              lang.label.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  Lifecycle
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  @override
  void onInit() {
    super.onInit();
    log('LanguageSelectionController → onInit');
    _loadSavedLanguage();
    searchController.addListener(() {
      searchQuery = searchController.text;
      update();
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  Methods
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  void selectLanguage(String languageId) {
    selectedLanguageId = languageId;
    update();
    log('LanguageSelectionController → selected: $languageId');
  }

  Future<void> onContinue() async {
    await SharedPreferenceService.saveStringValue(
      StorageConstants.selectedLanguage,
      selectedLanguageId,
    );
    log('LanguageSelectionController → continue with: $selectedLanguageId');
    Get.offAllNamed(RoutesConstants.loginScreen);
  }

  Future<void> _loadSavedLanguage() async {
    final String? savedLanguage = await SharedPreferenceService.getStringValue(
      StorageConstants.selectedLanguage,
    );
    if (savedLanguage != null && savedLanguage.isNotEmpty) {
      final LanguageOption? matchedOption = findLanguageOptionByValue(
        savedLanguage,
      );
      if (matchedOption != null) {
        selectedLanguageId = matchedOption.id;
      }
      update();
    }
  }
}

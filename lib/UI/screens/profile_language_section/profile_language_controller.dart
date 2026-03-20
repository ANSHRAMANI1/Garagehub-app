import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';
import 'package:garage_hub/UI/screens/language_selection_section/language_option.dart';

class ProfileLanguageController extends GetxController {
  final TextEditingController searchController = TextEditingController();

  String get screenTitle => AppConstants.languageText.tr;
  String get saveButtonText => AppConstants.saveText.tr;
  String selectedLanguageId = defaultLanguageOptions.first.id;
  String searchQuery = '';
  bool isSearchVisible = false;

  final List<LanguageOption> allLanguages = defaultLanguageOptions;

  List<LanguageOption> get filteredLanguages {
    if (searchQuery.isEmpty) return allLanguages;
    return allLanguages
        .where(
          (LanguageOption language) =>
              language.label.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    _loadSavedLanguage();
    searchController.addListener(() {
      searchQuery = searchController.text;
      update();
    });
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

  void onBack() {
    Get.back();
  }

  void toggleSearch() {
    isSearchVisible = !isSearchVisible;
    if (!isSearchVisible) {
      searchController.clear();
      searchQuery = '';
    }
    update();
  }

  void selectLanguage(String languageId) {
    selectedLanguageId = languageId;
    update();
  }

  Future<void> onSave() async {
    await SharedPreferenceService.saveStringValue(
      StorageConstants.selectedLanguage,
      selectedLanguageId,
    );
    Get.back();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}

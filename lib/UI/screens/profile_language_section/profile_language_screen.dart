import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/language_selector/common_language_screen.dart';

import 'profile_language_controller.dart';

class ProfileLanguageScreen extends GetView<ProfileLanguageController> {
  const ProfileLanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileLanguageController>(
      init: ProfileLanguageController(),
      builder: (ProfileLanguageController controller) {
        return CommonLanguageScreen(
          title: controller.screenTitle,
          onBack: controller.onBack,
          trailingIcon: Icons.search,
          onTrailingTap: controller.toggleSearch,
          languages: controller.filteredLanguages,
          selectedLanguageId: controller.selectedLanguageId,
          searchController: controller.searchController,
          onSearchChanged: (_) => controller.update(),
          onSelectLanguage: controller.selectLanguage,
          showSearchField: controller.isSearchVisible,
          buttonText: controller.saveButtonText,
          onButtonPressed: controller.onSave,
          useMaterialAppBar: true,
          listWrappedInSection: false,
          topListSpacing: 0.015,
        );
      },
    );
  }
}

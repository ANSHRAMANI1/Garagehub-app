import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/language_selector/common_language_screen.dart';
import 'package:garage_hub/UI/common_widgets/language_selector/common_language_selected_card.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/models/language_option.dart';
import '../../../../infrastructure/commons/screen_utils.dart';
import 'language_selection_controller.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// LANGUAGE SELECTION SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class LanguageSelectionScreen extends GetView<LanguageSelectionController> {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LanguageSelectionController>(
      init: LanguageSelectionController(),
      builder: (LanguageSelectionController controller) {
        final selected = controller.allLanguages.firstWhere(
          (LanguageOption l) => l.id == controller.selectedLanguageId,
          orElse: () => controller.allLanguages.first,
        );
        final List<LanguageOption> list = controller.filteredLanguages;

        return CommonLanguageScreen(
          title: AppConstants.languageText.tr,
          onBack: () => Get.back(),
          languages: list,
          selectedLanguageId: controller.selectedLanguageId,
          searchController: controller.searchController,
          onSearchChanged: (String val) {
            controller.searchQuery = val;
            controller.update();
          },
          onSelectLanguage: controller.selectLanguage,
          buttonText: AppConstants.continueText.tr,
          onButtonPressed: controller.onContinue,
          topSection: Padding(
            padding: EdgeInsets.only(
              top: screenHeight * 0.01,
              bottom: screenHeight * 0.01,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppConstants.chooseLanguageText.tr,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  AppConstants.selectLanguageDescText.tr,
                  style: TextStyle(
                    fontSize: 12,
                    color: ColorConstants.grey888,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  AppConstants.youSelectedText.tr,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                CommonLanguageSelectedCard(option: selected),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  AppConstants.allLanguageText.tr,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
              ],
            ),
          ),
        );
      },
    );
  }
}

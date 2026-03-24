import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/UI/common_widgets/skip_text_button.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'onboarding_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// ONBOARDING SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class OnboardingScreen extends GetView<OnboardingController> {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OnboardingController>(
      init: OnboardingController(),
      builder: (OnboardingController controller) {
        final List<String> onboardingImages = [
          ImageConstants.onboardFirst,
          ImageConstants.onboardSecond,
          ImageConstants.onboardThird,
        ];

        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          body: Container(
            height: screenHeight,
            width: screenWidth,
            color: ColorConstants.backgroundColor,
            child: Column(
              children: [
                // ── Skip Button ──
                Padding(
                  padding: EdgeInsets.only(
                    top: screenHeight * 0.06,
                    right: screenWidth * 0.06,
                  ),
                  child: SkipTextButton(
                    onPressed: () {
                      SharedPreferenceService.saveBoolValue(
                        StorageConstants.showOnboard,
                        false,
                      );
                      Get.toNamed(RoutesConstants.languageSelectionScreen);
                    },
                    text: AppConstants.skipText.tr,
                    textColor: ColorConstants.primaryBtnTextColor,
                  ),
                ),

                Expanded(
                  child: PageView.builder(
                    controller: controller.pageController,
                    onPageChanged: controller.onPageChanged,
                    itemCount: onboardingImages.length,
                    itemBuilder: (context, index) {
                      return Center(
                        child: SizedBox(
                          width: screenWidth * 0.45,
                          height: screenWidth * 0.45,
                          child: Image.asset(
                            onboardingImages[index],
                            fit: BoxFit.contain,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ── Page Indicators ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    onboardingImages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.01,
                      ),
                      height: screenHeight * 0.01,
                      width: controller.currentPage == index
                          ? screenWidth * 0.06
                          : screenWidth * 0.02,
                      decoration: BoxDecoration(
                        color: controller.currentPage == index
                            ? ColorConstants.primaryBtnColor
                            : ColorConstants.textFieldBorderColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),

                // ── Navigation Button ──
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.06,
                    vertical: screenHeight * 0.01,
                  ),
                  child: PrimaryActionButton(
                    onPressed: () {
                      if (controller.currentPage <
                          onboardingImages.length - 1) {
                        // Move to next page
                        controller.pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        // Last page - navigate to language selection
                        SharedPreferenceService.saveBoolValue(
                          StorageConstants.showOnboard,
                          false,
                        );
                        Get.offAllNamed(
                          RoutesConstants.languageSelectionScreen,
                        );
                      }
                    },
                    child: CustomBaseTextWidget(
                      title:
                          controller.currentPage < onboardingImages.length - 1
                          ? AppConstants.continueText.tr
                          : AppConstants.nextText.tr,
                      fontSize: 16,
                      fontFamily: FontConstant.archivoBold,
                      titleColor: ColorConstants.primaryBtnTextColor,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
              ],
            ),
          ),
        );
      },
    );
  }
}

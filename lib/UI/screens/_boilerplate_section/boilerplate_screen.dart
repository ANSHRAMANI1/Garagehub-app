import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/neho_app_theme.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'boilerplate_controller.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// BOILERPLATE SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
///
/// HOW TO USE:
/// 1. Copy this entire folder and rename it (e.g. "profile_section")
/// 2. Rename all files:  boilerplate_* → profile_*
/// 3. Find & Replace in all 3 files:
///      Boilerplate → Profile
///      boilerplate → profile
/// 4. Register the route in app_routes.dart / app_pages.dart
/// 5. Build your UI inside the Scaffold body below
///
class BoilerplateScreen extends GetView<BoilerplateController> {
  const BoilerplateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BoilerplateController>(
      init: BoilerplateController(),
      builder: (BoilerplateController controller) {
        final customColors = Theme.of(context).extension<MyCustomColors>()!;
        return Scaffold(
          backgroundColor: customColors.brandColor,

          // ── App Bar (optional – remove if not needed) ──
          appBar: AppBar(
            backgroundColor: customColors.brandColor,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios, color: customColors.onBoardTitleColor),
              onPressed: () => Get.back(),
            ),
            title: CustomBaseTextWidget(
              title: 'Screen Title', // TODO: replace with your title
              fontSize: 20,
              fontFamily: FontConstant.archivoBold,
              titleColor: customColors.onBoardTitleColor,
            ),
            centerTitle: true,
          ),

          // ── Body ──
          body: SafeArea(
            child: Obx(() {
              // ── Loading state ──
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              // ── Main content ──
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 24.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TODO: Add your widgets here

                    CustomBaseTextWidget(
                      title: 'Hello from Boilerplate!',
                      fontSize: 24,
                      fontFamily: FontConstant.archivoBold,
                      titleColor: customColors.onBoardTitleColor,
                    ),

                    const SizedBox(height: 16),

                    CustomBaseTextWidget(
                      title: 'Replace this content with your screen UI.',
                      fontSize: 16,
                      fontFamily: FontConstant.archivoRegular,
                      titleColor: customColors.onBoardDescColor,
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

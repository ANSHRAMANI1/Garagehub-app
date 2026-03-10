import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/neho_app_theme.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';

/// Shows a confirmation dialog before exiting the app.
///
/// Usage:
/// ```dart
/// PopScope(
///   canPop: false,
///   onPopInvokedWithResult: (didPop, result) {
///     if (!didPop) showExitConfirmationDialog(context);
///   },
///   child: ...
/// )
/// ```
void showExitConfirmationDialog(BuildContext context) {
  final customColors = Theme.of(context).extension<MyCustomColors>()!;

  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: customColors.brandColor,
        actionsPadding: EdgeInsets.zero,
        buttonPadding: EdgeInsets.zero,
        contentPadding: EdgeInsets.zero,
        iconPadding: EdgeInsets.zero,
        elevation: 10,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        titlePadding: EdgeInsets.zero,
        content: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomBaseTextWidget(
                title: 'Exit App',
                fontSize: 20,
                fontFamily: FontConstant.archivoBold,
                titleColor: customColors.onBoardTitleColor,
              ),
              const SizedBox(height: 12),
              CustomBaseTextWidget(
                title: 'Are you sure you want to exit?',
                fontSize: 16,
                fontFamily: FontConstant.archivoRegular,
                titleColor: customColors.onBoardDescColor,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(
                            color: customColors.customTextFieldBorderColor ??
                                Colors.grey,
                          ),
                        ),
                        child: CustomBaseTextWidget(
                          title: 'Cancel',
                          fontSize: 16,
                          fontFamily: FontConstant.archivoMedium,
                          titleColor: customColors.onBoardTitleColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          if (Platform.isAndroid) {
                            SystemNavigator.pop();
                          } else if (Platform.isIOS) {
                            exit(0);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: customColors.primaryButtonBgColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: CustomBaseTextWidget(
                          title: 'Exit',
                          fontSize: 16,
                          fontFamily: FontConstant.archivoMedium,
                          titleColor: customColors.primaryButtonTextColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

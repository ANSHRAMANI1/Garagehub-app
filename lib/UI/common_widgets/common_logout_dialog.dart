import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/method_constants.dart';
import 'package:flutter/material.dart';

class CommonLogoutDialog extends StatelessWidget {
  const CommonLogoutDialog({super.key, required this.loader, required this.onLogoutTap});
final bool loader;
final GestureTapCallback onLogoutTap;
  @override
  Widget build(BuildContext context) {
    return  AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      actionsPadding: EdgeInsets.zero,
      buttonPadding: EdgeInsets.zero,
      contentPadding: EdgeInsets.zero,
      iconPadding: EdgeInsets.zero,
      elevation: 10,
      insetPadding: const EdgeInsets.only(left: 20,right: 20),
      titlePadding: EdgeInsets.zero,
      content:
             Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                const SizedBox(height: 16),
                commonDivider(context, noPadding: true),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      CustomBaseTextWidget(
                        title: "Are you sure, you want to logout from app?",
                        titleColor: ColorConstants.primaryColor,
                        fontFamily: FontConstant.archivoMedium,
                        fontSize: 18,
                      ),
                      const SizedBox(height: 25),
                      Row(
                        children: [
                          /*Expanded(
                            child: CommonButton(
                              borderColor: ColorConstants.strokeColor,
                              buttonColor: Colors.transparent,
                              titleColor: ColorConstants.primaryTextColor,
                              title: AppConstants.cancel.tr,
                              onTap: () {
                                Get.back();
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: CommonButton(
                              title: AppConstants.logout.tr,
                              loader: loader,
                              onTap: onLogoutTap,
                            ),
                          ),*/
                                      ],
                      ),
                      const SizedBox(height: 20),

                    ],
                  ),
                )
              ],
            )

    );
  }
}

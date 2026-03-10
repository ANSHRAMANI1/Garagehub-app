import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/neho_app_theme.dart';
import 'package:garage_hub/UI/common_widgets/neho_custom_button.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import 'package:garage_hub/infrastructure/shared/network/internet_connection_controller.dart';

import '../../commons/constants/app_constants.dart';

class NoInternet extends StatelessWidget {
  final Color? bgColor;
  const NoInternet({super.key, required this.widget, this.bgColor});

  final Widget widget;
  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<MyCustomColors>()!;
    return GetBuilder<InternetConnectionController>(
      init: InternetConnectionController(),
      builder: (controller) {
        if (controller.isInternetConnected.value) {
          return widget;
        } else {
          return Scaffold(
              backgroundColor: bgColor ?? ColorConstants.backgroundColor, body: Container(
            color: Colors.white,
            height: double.infinity,
            width: double.infinity,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: SvgPicture.asset(
                      ImageConstants.noInternet,
                      height: 96,
                      width: 75,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    child: CustomBaseTextWidget(
                      title: AppConstants.connectionLost.tr,
                      titleColor: customColors.onBoardTitleColor,
                      fontSize: 24,
                      fontFamily: FontConstant.archivoSemiBold,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 34.0),
                    child: CustomBaseTextWidget(
                      title: AppConstants.checkWiFi.tr,
                      titleColor: customColors.onBoardDescColor,
                      fontSize: 16,
                      titleTextAlign: TextAlign.center,
                      fontFamily: FontConstant.archivoRegular,
                    ),
                  ),
                  SizedBox(height: 24,),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: NehoCustomButton(
                      buttonText: AppConstants.tryAgain.tr,
                      loading: false,
                      onCustomButtonTap: () {

                      },
                      isPrimary: true,
                    ),
                  )
                ],
              ),
            ),
          ));
        }
      },
    );
  }
}

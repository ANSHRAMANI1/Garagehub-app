import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'splash_controller.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double shortestSide = MediaQuery.of(context).size.shortestSide;
    final bool isTablet = shortestSide >= 600;
    final double logoSize = screenWidth * (isTablet ? 0.14 : 0.48);

    return Scaffold(
      backgroundColor: ColorConstants.white,
      body: Container(
        height: screenHeight,
        width: screenWidth,
        color: ColorConstants.white,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: logoSize,
              height: logoSize,
              child: Image.asset(ImageConstants.splashLogo, fit: BoxFit.contain),
            ),
            Padding(
              padding: EdgeInsets.only(top: logoSize + 24),
              child: const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: ColorConstants.primaryBtnColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

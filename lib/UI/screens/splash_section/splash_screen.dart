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
    return Scaffold(
      backgroundColor: ColorConstants.backgroundColor,
      body: Container(
        height: screenHeight,
        width: screenWidth,
        color: ColorConstants.backgroundColor,
        child: Center(
          child: SizedBox(
            width: screenWidth * 0.45,
            height: screenWidth * 0.45,
            child: Image.asset(ImageConstants.splashLogo, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

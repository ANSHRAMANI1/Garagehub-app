import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CommonInfoCard extends StatelessWidget {
  const CommonInfoCard({
    super.key,
    required this.title,
    required this.child,
    this.padding,
    this.showBorder = true,
    this.showShadow = true,
    this.showDivider = true,
  });

  final String title;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool showBorder;
  final bool showShadow;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      padding:
          padding ??
          EdgeInsets.symmetric(horizontal: w * 0.04, vertical: h * 0.018),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(14),
        border: showBorder ? Border.all(color: ColorConstants.greyE8) : null,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.black,
              fontFamily: FontConstant.archivoBold,
            ),
          ),
          SizedBox(height: h * 0.012),
          if (showDivider)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.01),
              child: Divider(
                height: h * 0.018,
                thickness: 1,
                color: ColorConstants.greyE8,
              ),
            ),
          if (showDivider) SizedBox(height: h * 0.010),
          child,
        ],
      ),
    );
  }
}

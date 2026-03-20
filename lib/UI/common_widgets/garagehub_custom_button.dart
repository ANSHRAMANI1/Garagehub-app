import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_inkwell_button.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';

class GarageHubCustomButton extends StatelessWidget {
  const GarageHubCustomButton({
    super.key,
    this.buttonText = "",
    this.isPrimary,
    this.color,
    this.titleColor,
    this.loaderColor,
    this.secondary,
    this.iconWidget,
    this.onCustomButtonTap,
    this.loading,
  });

  final bool? isPrimary;
  final bool? secondary;
  final String? buttonText;
  final Color? color;
  final Color? titleColor;
  final Color? loaderColor;
  final Widget? iconWidget;
  final GestureTapCallback? onCustomButtonTap;
  final bool? loading;

  @override
  Widget build(BuildContext context) {
    return CustomInkWell(
      onTap: onCustomButtonTap,
      child: Container(
        height: 56,
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.all(Radius.circular(16.0)),
            side: BorderSide(
              color:
                  (isPrimary != null && isPrimary!) ||
                      (secondary != null && secondary!)
                  ? ColorConstants.transparent
                  : ColorConstants.textFieldBorderColor,
            ),
          ),
          color: isPrimary != null && isPrimary!
              ? color ?? ColorConstants.primaryBtnColor
              : secondary != null && secondary!
              ? ColorConstants.textFieldBorderColor
              : ColorConstants.transparent,
        ),
        child: loading != null && loading!
            ? Center(
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    color: loaderColor ?? ColorConstants.white,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  iconWidget ?? Container(),
                  iconWidget != null ? SizedBox(width: 8) : Container(),
                  CustomBaseTextWidget(
                    title: buttonText,
                    titleColor:
                        titleColor ??
                        (isPrimary != null && isPrimary!
                            ? ColorConstants.primaryBtnTextColor
                            : secondary != null && secondary!
                            ? titleColor ?? ColorConstants.titleTextColor
                            : ColorConstants.secondaryBtnTextColor),
                    fontSize: 16,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ],
              ),
      ),
    );
  }
}

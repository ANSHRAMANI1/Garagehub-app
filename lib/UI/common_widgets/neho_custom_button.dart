import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_inkwell_button.dart';
import 'package:garage_hub/UI/common_widgets/neho_app_theme.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';

class NehoCustomButton extends StatelessWidget {
  const NehoCustomButton({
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
    final customColors = Theme.of(context).extension<MyCustomColors>()!;
    return
      CustomInkWell(
      onTap: onCustomButtonTap,
      child: Container(
        height: 56,
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.all(Radius.circular(16.0)),
            side: BorderSide(
              color: (isPrimary != null && isPrimary!) || (secondary != null && secondary!)
                  ? Colors.transparent
                  : customColors.customTextFieldBorderColor!,
            ),
          ),
          color: isPrimary != null && isPrimary!
              ? color ?? customColors.primaryButtonBgColor
              : secondary != null && secondary!
              ? customColors.customTextFieldBorderColor
              : customColors.secondaryButtonBgColor,
        ),
        child: loading != null && loading!
            ? Center(child: SizedBox(height: 24,width: 24,child: CircularProgressIndicator(color: loaderColor??customColors.toggleColor,)))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  iconWidget ?? Container(),
                  iconWidget != null ? SizedBox(width: 8) : Container(),
                  CustomBaseTextWidget(
                    title: buttonText,
                    titleColor: titleColor ?? (isPrimary != null && isPrimary!
                        ? customColors.primaryButtonTextColor
                        : secondary != null && secondary!
                        ?  (titleColor != null )?titleColor:customColors.onBoardTitleColor
                        : customColors.secondaryButtonTextColor),
                    fontSize: 16,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ],
              ),
      ),
    );
  }
}

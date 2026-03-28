import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CommonDialog extends StatelessWidget {
  const CommonDialog({
    super.key,
    required this.child,
    this.title,
    this.onClose,
    this.showCloseButton = true,
    this.padding,
    this.insetPadding,
  });

  final Widget child;
  final String? title;
  final VoidCallback? onClose;
  final bool showCloseButton;
  final EdgeInsetsGeometry? padding;
  final EdgeInsets? insetPadding;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ColorConstants.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      insetPadding: insetPadding ?? EdgeInsets.symmetric(horizontal: w * 0.035),
      child: Padding(
        padding:
            padding ??
            EdgeInsets.fromLTRB(w * 0.05, h * 0.025, w * 0.05, h * 0.04),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showCloseButton || title != null)
              Row(
                children: [
                  Expanded(
                    child: title == null
                        ? const SizedBox.shrink()
                        : Text(
                            title!,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: ColorConstants.black,
                              fontFamily: FontConstant.archivoMedium,
                            ),
                          ),
                  ),
                  if (showCloseButton)
                    InkWell(
                      onTap: onClose ?? () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(18),
                      child: Icon(
                        Icons.cancel_outlined,
                        size: h * 0.032,
                        color: ColorConstants.grey6A,
                      ),
                    ),
                ],
              ),
            if (showCloseButton || title != null) SizedBox(height: h * 0.02),
            child,
          ],
        ),
      ),
    );
  }
}

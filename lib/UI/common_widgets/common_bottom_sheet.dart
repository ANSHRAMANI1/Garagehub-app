import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CommonBottomSheet extends StatelessWidget {
  const CommonBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.showDivider = true,
    this.margin,
    this.padding,
  });

  final String title;
  final Widget child;
  final VoidCallback? onClose;
  final bool showDivider;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? EdgeInsets.zero,
      padding:
          padding ??
          EdgeInsets.fromLTRB(w * 0.05, h * 0.028, w * 0.05, h * 0.02),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
              InkWell(
                onTap: onClose ?? () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(20),
                child: Icon(
                  Icons.cancel_outlined,
                  size: h * 0.030,
                  color: ColorConstants.grey6A,
                ),
              ),
            ],
          ),
          if (showDivider) ...[
            SizedBox(height: h * 0.014),
            Divider(color: ColorConstants.greyE8, thickness: 1, height: 1),
            SizedBox(height: h * 0.026),
          ],
          child,
        ],
      ),
    );
  }
}

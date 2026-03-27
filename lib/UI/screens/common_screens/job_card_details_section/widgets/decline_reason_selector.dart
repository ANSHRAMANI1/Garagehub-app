import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class DeclineReasonSelector extends StatelessWidget {
  const DeclineReasonSelector({
    super.key,
    required this.isOpen,
    required this.reasons,
    required this.selected,
    required this.onToggleOpen,
    required this.onReasonToggle,
  });

  final bool isOpen;
  final List<String> reasons;
  final Set<String> selected;
  final VoidCallback onToggleOpen;
  final ValueChanged<String> onReasonToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppConstants.declineReasonTitle.tr,
          style: TextStyle(
            fontSize: 12.5,
            color: ColorConstants.grey888,
            fontFamily: FontConstant.archivoMedium,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: h * 0.008),
        GestureDetector(
          onTap: onToggleOpen,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: w * 0.04,
              vertical: h * 0.014,
            ),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColorConstants.greyE8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selected.isEmpty
                      ? AppConstants.selectText.tr
                      : selected.join(', '),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: ColorConstants.grey888,
                    fontFamily: FontConstant.archivoRegular,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Icon(
                  isOpen
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: ColorConstants.grey888,
                ),
              ],
            ),
          ),
        ),
        if (isOpen) ...[
          SizedBox(height: h * 0.012),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: w * 0.04,
              vertical: h * 0.016,
            ),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ColorConstants.greyE8),
              boxShadow: [
                BoxShadow(
                  color: ColorConstants.blackWithAlpha08,
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: reasons
                  .map(
                    (reason) => _ReasonRow(
                      label: reason,
                      selected: selected.contains(reason),
                      onTap: () => onReasonToggle(reason),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class _ReasonRow extends StatelessWidget {
  const _ReasonRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: h * 0.008),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: selected
                      ? ColorConstants.primaryBtnColor
                      : ColorConstants.greyD5,
                  width: 1.2,
                ),
                color: selected
                    ? ColorConstants.primaryBtnColor
                    : ColorConstants.white,
              ),
              child: selected
                  ? Icon(
                      Icons.check,
                      color: ColorConstants.white,
                      size: 12,
                    )
                  : null,
            ),
            SizedBox(width: w * 0.03),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                color: ColorConstants.grey888,
                fontFamily: FontConstant.archivoRegular,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

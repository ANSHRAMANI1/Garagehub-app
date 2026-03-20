import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class ActionDialog extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String confirmText;
  final String cancelText;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const ActionDialog({
    Key? key,
    required this.icon,
    required this.title,
    required this.description,
    required this.confirmText,
    required this.cancelText,
    required this.onConfirm,
    required this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: w * 0.06),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: w * 0.06, vertical: w * 0.06),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Close Button Row
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: onCancel,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: w * 0.01, vertical: w * 0.01),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade400, width: w * 0.004),
                    ),
                    child: Icon(
                      Icons.close,
                      size: h * 0.02,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: h * 0.02),
            
            // Icon
            Icon(
              icon,
              size: h * 0.07,
              color: Colors.grey.shade600,
            ),
            SizedBox(height: h * 0.03),

            // Title
            Text(
              title,
              style: TextStyle(
                fontFamily: FontConstant.archivoSemiBold,
                fontSize: h * 0.024,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: h * 0.015),

            // Description
            Text(
              description,
              style: TextStyle(
                fontFamily: FontConstant.archivoMedium,
                fontSize: h * 0.017,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: h * 0.04),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: h * 0.017),
                      side: BorderSide(color: Colors.grey.shade800),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      cancelText,
                      style: TextStyle(
                        fontFamily: FontConstant.archivoSemiBold,
                        fontSize: h * 0.017,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: w * 0.04),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: h * 0.017),
                      backgroundColor: ColorConstants.primaryBtnColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      confirmText,
                      style: TextStyle(
                        fontFamily: FontConstant.archivoSemiBold,
                        fontSize: h * 0.017,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

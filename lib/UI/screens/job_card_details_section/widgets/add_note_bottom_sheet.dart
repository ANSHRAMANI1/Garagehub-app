import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_dialog.dart';
import 'package:garage_hub/UI/common_widgets/common_bottom_sheet.dart';
import 'package:garage_hub/UI/screens/job_card_details_section/job_card_details_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:image_picker/image_picker.dart';

class AddNoteBottomSheet extends StatelessWidget {
  const AddNoteBottomSheet({super.key, required this.controller});

  final JobCardDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return CommonBottomSheet(
      title: 'Add Note',
      child: GetBuilder<JobCardDetailsController>(
        builder: (_) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Vehicle Image',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
              SizedBox(height: h * 0.012),
              _VehicleImagePickerCard(controller: controller),
              SizedBox(height: h * 0.020),
              const Text(
                'Notes',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
              SizedBox(height: h * 0.010),
              TextField(
                controller: controller.noteTextController,
                maxLines: 5,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontFamily: FontConstant.archivoRegular,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter notes',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9B9B9B),
                    fontFamily: FontConstant.archivoRegular,
                  ),
                  filled: true,
                  fillColor: ColorConstants.white,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: w * 0.04,
                    vertical: h * 0.018,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFFD0D0D0),
                      width: 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFFD0D0D0),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFF8A8A8A),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
              SizedBox(height: h * 0.026),
              SizedBox(
                width: double.infinity,
                child: PrimaryActionButton(
                  onPressed: controller.onSaveNoteTap,
                  borderRadius: 16,
                  padding: EdgeInsets.symmetric(vertical: h * 0.018),
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontFamily: FontConstant.archivoMedium,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _VehicleImagePickerCard extends StatelessWidget {
  const _VehicleImagePickerCard({required this.controller});

  final JobCardDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showImageSourceBottomSheet(context),
      borderRadius: BorderRadius.circular(16),
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: const Color(0xFFD0D0D0),
          radius: 16,
        ),
        child: Container(
          width: w * 0.44,
          height: h * 0.15,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          alignment: Alignment.center,
          child: controller.selectedVehicleImagePath == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.file_upload_outlined,
                      color: const Color(0xFF8E8E8E),
                      size: h * 0.034,
                    ),
                    SizedBox(height: h * 0.006),
                    const Text(
                      'Upload',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF8E8E8E),
                        fontFamily: FontConstant.archivoMedium,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    File(controller.selectedVehicleImagePath!),
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
        ),
      ),
    );
  }

  void _showImageSourceBottomSheet(BuildContext context) {
    Get.dialog<void>(
      _ImageSourceDialog(controller: controller),
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.35),
    );
  }
}

class _ImageSourceDialog extends StatelessWidget {
  const _ImageSourceDialog({required this.controller});

  final JobCardDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      padding: EdgeInsets.fromLTRB(w * 0.05, h * 0.02, w * 0.05, h * 0.035),
      child: Row(
        children: [
          Expanded(
            child: _ImageSourceOptionCard(
              label: 'Gallery',
              icon: Icons.photo_library_outlined,
              onTap: () async {
                Get.back<void>();
                await controller.onPickVehicleImage(ImageSource.gallery);
              },
            ),
          ),
          SizedBox(width: w * 0.05),
          Expanded(
            child: _ImageSourceOptionCard(
              label: 'Camera',
              icon: Icons.photo_camera_outlined,
              onTap: () async {
                Get.back<void>();
                await controller.onPickVehicleImage(ImageSource.camera);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageSourceOptionCard extends StatelessWidget {
  const _ImageSourceOptionCard({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: h * 0.18,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF9C9C9C), width: 1),
            ),
            child: Center(
              child: Icon(icon, size: h * 0.05, color: Colors.black),
            ),
          ),
          SizedBox(height: h * 0.018),
          Text(
            label,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Colors.black,
              fontFamily: FontConstant.archivoMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final RRect rRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final Path path = Path()..addRRect(rRect);
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      const double dashWidth = 6;
      const double dashGap = 5;
      while (distance < metric.length) {
        final double next = math.min(distance + dashWidth, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

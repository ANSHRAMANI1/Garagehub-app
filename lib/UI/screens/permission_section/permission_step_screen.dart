import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/permission_section/permission_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';

class PermissionStepScreen extends GetView<PermissionController> {
  const PermissionStepScreen({
    super.key,
    required this.permission,
    required this.title,
    required this.description,
  });

  final String permission;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PermissionController>(
      builder: (PermissionController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Column(
                children: <Widget>[
                  SizedBox(height: screenHeight * 0.018),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: controller.skipCurrentPermission,
                      style: TextButton.styleFrom(
                        foregroundColor: ColorConstants.grey888,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      iconAlignment: IconAlignment.end,
                      icon: Icon(
                        Icons.chevron_right_rounded,
                        color: ColorConstants.grey9B,
                        size: screenHeight * 0.032,
                      ),
                      label: Text(
                        AppConstants.skipText.tr,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: ColorConstants.grey9B,
                          fontFamily: FontConstant.archivoMedium,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  _PermissionIllustration(permission: permission),
                  SizedBox(height: screenHeight * 0.055),
                  _PagerIndicator(
                    activeIndex: controller.currentStepIndex,
                    totalCount: PermissionController.permissionOrder.length,
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: ColorConstants.black,
                      fontFamily: FontConstant.archivoBold,
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: screenHeight * 0.008),
                    width: screenWidth * 0.13,
                    height: 3,
                    decoration: BoxDecoration(
                      color: ColorConstants.black,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.028),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                    ),
                    child: Text(
                      description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.55,
                        color: ColorConstants.grey7F,
                        fontFamily: FontConstant.archivoRegular,
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                  SizedBox(
                    width: double.infinity,
                    height: screenHeight * 0.058,
                    child: PrimaryActionButton(
                      onPressed: controller.requestCurrentPermission,
                      height: screenHeight * 0.058,
                      width: double.infinity,
                      borderRadius: 14,
                      isDisabled: controller.isRequestingPermission,
                      isLoading: controller.isRequestingPermission,
                      loadingWidget: const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: ColorConstants.white,
                        ),
                      ),
                      text: AppConstants.allowPermissionText.tr,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.035),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PagerIndicator extends StatelessWidget {
  const _PagerIndicator({required this.activeIndex, required this.totalCount});

  final int activeIndex;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(totalCount, (int index) {
        final bool isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: isActive ? 40 : 14,
          height: 14,
          decoration: BoxDecoration(
            color: isActive ? ColorConstants.black : ColorConstants.greyD2,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

class _PermissionIllustration extends StatelessWidget {
  const _PermissionIllustration({required this.permission});

  final String permission;

  @override
  Widget build(BuildContext context) {
    final double size = screenWidth * 0.5;

    return SizedBox(
      width: size + 80,
      height: size + 40,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            bottom: size * 0.12,
            child: Container(
              width: size * 0.72,
              height: 14,
              decoration: BoxDecoration(
                color: ColorConstants.greyD5,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(left: 0, bottom: size * 0.18, child: _dash()),
          Positioned(right: 0, bottom: size * 0.18, child: _dash()),
          Positioned(
            top: size * 0.08,
            left: size * 0.12,
            child: _DecorativeArc(flip: false),
          ),
          Positioned(
            top: size * 0.04,
            right: size * 0.08,
            child: _DecorativeArc(flip: true, isLight: true),
          ),
          Positioned(
            bottom: size * 0.16,
            child: _buildCenterIllustration(size),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterIllustration(double size) {
    switch (permission) {
      case 'camera':
        return SvgPicture.asset(
          'assets/svgs/camera_permission_icon.svg',
          width: size,
          height: size * 0.72,
          fit: BoxFit.contain,
        );
      case 'storage':
        return SvgPicture.asset(
          'assets/svgs/storage_permission_icon.svg',
          width: size * 0.92,
          height: size * 0.72,
          fit: BoxFit.contain,
        );
      case 'notification':
      default:
        return SizedBox(
          width: size * 0.88,
          height: size * 0.72,
          child: CustomPaint(painter: _BellPainter()),
        );
    }
  }

  Widget _dash() {
    return Container(
      width: 32,
      height: 2,
      decoration: BoxDecoration(
        color: ColorConstants.grey8F,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _DecorativeArc extends StatelessWidget {
  const _DecorativeArc({required this.flip, this.isLight = false});

  final bool flip;
  final bool isLight;

  @override
  Widget build(BuildContext context) {
    return Transform.flip(
      flipX: flip,
      child: SizedBox(
        width: 74,
        height: 74,
        child: CustomPaint(
          painter: _ArcPainter(
            color: isLight ? ColorConstants.greyBD : ColorConstants.grey77,
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final Path path = Path()
      ..addArc(
        Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
        2.7,
        1.7,
      );

    canvas.drawPath(
      dashPath(path, dashArray: CircularIntervalList<double>(<double>[5, 4])),
      paint,
    );

    final Path triangle = Path()
      ..moveTo(size.width * 0.74, size.height * 0.2)
      ..lineTo(size.width * 0.85, size.height * 0.17)
      ..lineTo(size.width * 0.8, size.height * 0.08)
      ..close();

    canvas.drawPath(
      triangle,
      Paint()
        ..color = ColorConstants.transparent
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(triangle, paint);
  }

  @override
  bool shouldRepaint(covariant _ArcPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _BellPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = ColorConstants.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path bell = Path()
      ..moveTo(size.width * 0.3, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.7,
        size.width * 0.18,
        size.height * 0.62,
      )
      ..lineTo(size.width * 0.24, size.height * 0.48)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.18,
        size.width * 0.5,
        size.height * 0.18,
      )
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.18,
        size.width * 0.76,
        size.height * 0.48,
      )
      ..lineTo(size.width * 0.82, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.7,
        size.width * 0.7,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.57,
        size.height * 0.76,
        size.width * 0.3,
        size.height * 0.72,
      );

    canvas.drawPath(bell, stroke);

    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.14), 10, stroke);

    canvas.drawLine(
      Offset(size.width * 0.44, size.height * 0.77),
      Offset(size.width * 0.56, size.height * 0.77),
      stroke,
    );

    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * 0.5, size.height * 0.78),
        radius: 16,
      ),
      0.15,
      2.85,
      false,
      stroke,
    );

    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * 0.22, size.height * 0.3),
        radius: 22,
      ),
      4.9,
      1.2,
      false,
      stroke,
    );

    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * 0.78, size.height * 0.34),
        radius: 22,
      ),
      3.3,
      1.2,
      false,
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Path dashPath(Path source, {required CircularIntervalList<double> dashArray}) {
  final Path dest = Path();
  for (final PathMetric metric in source.computeMetrics()) {
    double distance = 0.0;
    bool draw = true;
    while (distance < metric.length) {
      final double len = dashArray.next;
      if (draw) {
        dest.addPath(metric.extractPath(distance, distance + len), Offset.zero);
      }
      distance += len;
      draw = !draw;
    }
  }
  return dest;
}

class CircularIntervalList<T> {
  CircularIntervalList(this._values);

  final List<T> _values;
  int _idx = 0;

  T get next {
    if (_values.isEmpty) {
      throw StateError('The list must not be empty.');
    }
    final T result = _values[_idx];
    _idx = (_idx + 1) % _values.length;
    return result;
  }
}

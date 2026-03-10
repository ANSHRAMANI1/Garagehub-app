import 'dart:ui';

import 'package:flutter/material.dart';

class CommonGlassContainer extends StatelessWidget {
  final double? width;
  final double? height;
  final Widget? child;
  final double radius;
  final double blur;
  final EdgeInsets padding;

  const CommonGlassContainer({
    super.key,
    this.width,
    this.height,
    this.child,
    this.radius = 16,
    this.blur = 10,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    final isLight =
        Theme.of(context).brightness == Brightness.light;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child:

         Container(
          width: width,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
          ),
          constraints: const BoxConstraints(minHeight: 100),
          // auto height
          child: child,
        ),

    );
  }
}

class CommonGlassContainer2 extends StatelessWidget {
  final double? width;
  final double? height;
  final Widget? child;
  final double radius;
  final double blur;
  final EdgeInsets padding;

  const CommonGlassContainer2({
    super.key,
    this.width,
    this.height,
    this.child,
    this.radius = 16,
    this.blur = 10,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    final isLight =
        Theme.of(context).brightness == Brightness.light;

    return CustomPaint(
      painter: _GlassBorderPainter(
        isLight: isLight,
        radius: radius,
        strokeWidth: 1.5,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            width: width ?? double.infinity,
            height: height,
            // null = auto-height
            padding: padding,
            constraints: const BoxConstraints(minHeight: 0),

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),

              /// ⭐ SAME INNER GRADIENT AS GlassKit
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0.1, 0.8],
                colors: isLight
                    ? [
                        Colors.black.withValues(alpha: 0.08),
                        Colors.black.withValues(alpha: 0.01),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.08),
                        Colors.white.withValues(alpha: 0.01),
                      ],
              ),
            ),

            child: child,
          ),
        ),
      ),
    );
  }
}

class ChatCommonGlassContainer extends StatelessWidget {
  final double? width;
  final double? height;
  final Widget? child;
  final double radius;
  final double blur;
  final EdgeInsets padding;

  const ChatCommonGlassContainer({
    super.key,
    this.width,
    this.height,
    this.child,
    this.radius = 0,
    this.blur = 10,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    final isLight =
        Theme.of(context).brightness == Brightness.light;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child:  Container(
          width: width,
          padding: padding,
          constraints: const BoxConstraints(minHeight: 100), // auto height
          child: child,
        ),

    );
  }
}

class StreakGlassContainer extends StatelessWidget {
  final double? width;
  final double? height;
  final Widget? child;
  final double radius;
  final double blur;
  final EdgeInsets padding;

  const StreakGlassContainer({
    super.key,
    this.width,
    this.height,
    this.child,
    this.radius = 16,
    this.blur = 10,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    final isLight =
        Theme.of(context).brightness == Brightness.light;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: Container(
          width: width,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
          ),
          constraints: const BoxConstraints(minHeight: 100),
          // auto height
          child: child,
        ),

    );
  }
}

/// ⭐ PERFECT GLASSKIT BORDER PAINTER
class _GlassBorderPainter extends CustomPainter {
  final bool isLight;
  final double radius;
  final double? strokeWidth;

  _GlassBorderPainter({
    required this.isLight,
    required this.radius,
    this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final rRect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    /// MULTI-STOP BORDER GRADIENT (EXACT LIKE GLASSKIT DARK MODE)
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isLight
          ? [
              Colors.transparent,
              Colors.white.withValues(alpha: 0.20),
              Colors.transparent,
            ]
          : [
              Colors.white.withValues(alpha: 0.4),
              Colors.white.withValues(alpha: 0.08),
              Colors.black.withValues(alpha: 0.05),
              Colors.white.withValues(alpha: 0.08),
              Colors.white.withValues(alpha: 0.4),
            ],
      stops: isLight ? [0.0, 0.5, 1.0] : [0.0, 0.25, 0.50, 0.75, 1.0],
    ).createShader(rect);

    final paint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth ?? 1.5;

    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(_) => true;
}

/// ⭐ PERFECT GLASSKIT BORDER PAINTER

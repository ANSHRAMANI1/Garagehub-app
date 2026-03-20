import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:garage_hub/UI/common_widgets/common_inkwell_button.dart';
import 'package:garage_hub/UI/commons/text_widgets/base/custom_base_text_widget.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';

/// Public API: call this to show the toast.
void showToast({
  required BuildContext context,
  required String title,
  required String message,
  required Color toastColor,
  Duration duration = const Duration(seconds: 3),
  required int status,
}) {
  final overlay = Overlay.of(context);

  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => ToastHost(
      title: title,
      message: message,
      toastColor: toastColor,
      duration: duration,
      status: status,
      onRequestClose: () {
        // remove if still mounted/inserted
        if (entry.mounted) entry.remove();
      },
    ),
  );

  overlay.insert(entry);
}

/// INTERNAL: Stateful host that owns the AnimationController.
class ToastHost extends StatefulWidget {
  final String title;
  final String message;
  final Color toastColor;
  final int status;
  final Duration duration;
  final VoidCallback onRequestClose;

  const ToastHost({
    super.key,
    required this.title,
    required this.message,
    required this.status,
    required this.toastColor,
    required this.duration,
    required this.onRequestClose,
  });

  @override
  State<ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<ToastHost> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _slideController;

  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // controller owned by this State (valid vsync)
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -1.2), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    // When the animation completes, request overlay removal.
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Widget might have been removed by user earlier — only remove if still mounted
        if (mounted) widget.onRequestClose();
      }
    });

    // start progress animation
    _slideController.forward();
    _controller.forward();
  }

  void _closeToast() async {
    if (!_slideController.isAnimating) {
      await _slideController.reverse(); // animate out
    }

    if (mounted) widget.onRequestClose();
  }

  @override
  void dispose() {
    _controller.stop();
    _controller.dispose();
    _slideController.stop();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Positioned near top (adjust as needed)
    return Positioned(
      top: 12 + MediaQuery.of(context).padding.top,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _slideAnimation,
        child: Material(
          color: Colors.transparent,
          shadowColor: ColorConstants.titleTextColor.withValues(alpha: 0.3),
          elevation: 10,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              decoration: BoxDecoration(
                color: Color(0XFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.9),
                    blurRadius: 14,
                    offset: const Offset(0, 0),
                    blurStyle: BlurStyle.outer,
                  ),
                ],
              ),
              // entire content + animated progress bar stacked
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.all(
                                Radius.circular(8),
                              ),
                            ),
                            color: widget.status == 0
                                ? ColorConstants.greenSuccess
                                : ColorConstants.redError,
                            shadows: [
                              BoxShadow(
                                color: widget.status == 0
                                    ? ColorConstants.greenSuccess
                                    : ColorConstants.redError,
                                offset: Offset.zero,
                                blurRadius: 75,
                              ),
                            ],
                          ),
                          height: 36,
                          width: 36,
                          child: Center(
                            child: SvgPicture.asset(
                              widget.status == 0
                                  ? ImageConstants.successIcon
                                  : ImageConstants.errorIcon,
                              colorFilter: ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // text column
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 4.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomBaseTextWidget(
                                  title: widget.title,
                                  fontSize: 14,
                                  fontFamily: FontConstant.archivoSemiBold,
                                  titleColor: widget.status == 0
                                      ? ColorConstants.greenSuccess
                                      : ColorConstants.redError,
                                  height: 1.25,
                                ),
                                CustomBaseTextWidget(
                                  title: widget.message,
                                  fontSize: 12,
                                  fontFamily: FontConstant.archivoRegular,
                                  titleColor: ColorConstants.hintTextColor,
                                  height: 1.25,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // close button
                        CustomInkWell(
                          onTap: _closeToast,
                          child: SvgPicture.asset(
                            ImageConstants.closeIcon,
                            colorFilter: ColorFilter.mode(
                              ColorConstants.titleTextColor,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // animated bottom progress bar
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: SizedBox(
                      height: 4,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          final progress = _controller.value;
                          return Align(
                            alignment: Alignment.bottomLeft,
                            child: FractionallySizedBox(
                              widthFactor: 1.0 - progress,
                              child: Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  color: widget.status == 0
                                      ? ColorConstants.greenSuccess
                                      : ColorConstants.redError,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

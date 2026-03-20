import 'dart:async';
import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';

class ResendTimerButton extends StatefulWidget {
  final int initialSeconds;
  final VoidCallback onResend;

  const ResendTimerButton({
    super.key,
    this.initialSeconds = 180,
    required this.onResend,
  });

  @override
  State<ResendTimerButton> createState() => _ResendTimerButtonState();
}

class _ResendTimerButtonState extends State<ResendTimerButton> {
  late int _secondsRemaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer(widget.initialSeconds);
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    setState(() => _secondsRemaining = seconds);
    if (seconds <= 0) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          t.cancel();
        }
      });
    });
  }

  String _formatMMSS(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _onTap() {
    if (_secondsRemaining > 0) return;
    widget.onResend();
    // restart timer after resend (you can change seconds)
    _startTimer(widget.initialSeconds);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWaiting = _secondsRemaining > 0;

    // Text styles similar to screenshot:
    final labelStyle = TextStyle(
      color: ColorConstants.hintTextColor,
      fontSize: 14, // adjust to match your screenshot
      height: 1.0,
      fontFamily: FontConstant.archivoRegular,
    );

    final timerStyle = TextStyle(
      fontSize: 16,
      color: ColorConstants.titleTextColor,
      fontFamily: FontConstant.archivoMedium,
      decoration: isWaiting ? TextDecoration.none : TextDecoration.underline,
    );

    // The underline (blue) is implemented using a bottom border.
    // You can wrap only the countdown or the whole row — below uses whole row.
    return GestureDetector(
      onTap: _onTap,
      behavior: HitTestBehavior.opaque,
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: isWaiting ? 'Resend Code in ' : 'Resend',
              style: isWaiting
                  ? labelStyle
                  : timerStyle.copyWith(color: ColorConstants.pinkPrimary),
            ),
            if (isWaiting)
              TextSpan(text: _formatMMSS(_secondsRemaining), style: timerStyle),
          ],
        ),
      ),
    );
  }
}

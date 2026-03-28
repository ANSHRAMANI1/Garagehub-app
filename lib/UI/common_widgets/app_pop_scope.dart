import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_exit_dialog.dart';

typedef RootBackHandler = bool Function();

class AppPopScope extends StatelessWidget {
  final Widget child;
  final RootBackHandler? onRootBack;

  const AppPopScope({
    super.key,
    required this.child,
    this.onRootBack,
  });

  @override
  Widget build(BuildContext context) {
    final NavigatorState navigator = Navigator.of(context);
    final bool canPop = navigator.canPop();

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop || canPop) {
          return;
        }

        final bool handled = onRootBack?.call() ?? false;
        if (handled) {
          return;
        }

        showExitConfirmationDialog();
      },
      child: child,
    );
  }
}

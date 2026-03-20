import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';

/// Returns the screen height using the global navigator key context.
double get screenHeight => MediaQuery.of(Keys.navKey.currentContext!).size.height;

/// Returns the screen width using the global navigator key context.
double get screenWidth => MediaQuery.of(Keys.navKey.currentContext!).size.width;

/// Shorthand for screenHeight
double get h => screenHeight;

/// Shorthand for screenWidth
double get w => screenWidth;

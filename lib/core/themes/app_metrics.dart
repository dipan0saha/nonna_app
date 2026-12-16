import 'package:flutter/material.dart';

/// Shared layout metrics (onboarding prototype + app shell).
class AppMetrics {
  AppMetrics._();

  /// Branded content surfaces ([NonnaSurface], home tiles, hero cards).
  static const double surfaceRadius = 16;
  static const double surfacePadding = 18;
  static const EdgeInsets surfacePaddingInsets = EdgeInsets.all(surfacePadding);
  static const EdgeInsets surfaceMargin = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 8,
  );

  static const double horizontalPadding = 26;
  static const double fieldRadius = 12;
  static const double buttonRadius = 999;

  /// WCAG / Material minimum touch target (do not use as max button height).
  static const double buttonMinTouchTarget = 44;

  /// Canonical pill CTA height ([AppTheme] elevated/outlined buttons).
  ///
  /// Must be >= [buttonMinTouchTarget] and leave room for label text inside
  /// [buttonVerticalPadding]. Do not wrap themed buttons in a fixed-height box.
  static const double buttonMinHeight = 52;

  static const double buttonHorizontalPadding = 24;
  static const double buttonVerticalPadding = 15;
  static const double headlineSize = 24;
  static const double supportTextSize = 14.5;
  static const double dotSize = 7;
  static const double activeDotWidth = 20;
  static const double activeDotRadius = 5;
}

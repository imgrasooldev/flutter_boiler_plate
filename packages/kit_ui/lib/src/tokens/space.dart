import 'package:flutter/widgets.dart';

/// Spacing scale on a 4-point grid. Use these, never raw numbers.
abstract final class Space {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Default padding around a screen's content.
  static const EdgeInsets screen = EdgeInsets.all(md);

  /// Gaps for `Column` / `Row` children.
  static const Widget gapXs = SizedBox.square(dimension: xs);
  static const Widget gapSm = SizedBox.square(dimension: sm);
  static const Widget gapMd = SizedBox.square(dimension: md);
  static const Widget gapLg = SizedBox.square(dimension: lg);
  static const Widget gapXl = SizedBox.square(dimension: xl);
}

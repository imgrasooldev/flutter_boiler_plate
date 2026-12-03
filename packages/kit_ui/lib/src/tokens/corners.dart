import 'package:flutter/widgets.dart';

/// Corner radius scale.
abstract final class Corners {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;

  static const BorderRadius smBorder = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdBorder = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBorder = BorderRadius.all(Radius.circular(lg));
}

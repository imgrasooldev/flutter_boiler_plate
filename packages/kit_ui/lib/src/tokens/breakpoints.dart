/// Window size classes, following Material 3.
enum WindowSize {
  /// Phones in portrait.
  compact,

  /// Large phones in landscape, small tablets.
  medium,

  /// Tablets, desktop, web.
  expanded;

  static WindowSize fromWidth(double width) => switch (width) {
    < 600 => compact,
    < 840 => medium,
    _ => expanded,
  };

  bool get isCompact => this == compact;
}

/// Content never grows wider than this, even on desktop.
const double maxContentWidth = 720;

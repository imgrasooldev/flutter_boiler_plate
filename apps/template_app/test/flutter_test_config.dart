import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test file in this folder.
///
/// Golden images are drawn by the Flutter test engine, which differs by a
/// few anti-aliased pixels between Windows, macOS and Linux (CI). A small
/// tolerance keeps one set of goldens valid everywhere while still failing
/// on a real layout or colour change.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (goldenFileComparator case final LocalFileComparator local) {
    goldenFileComparator = _TolerantComparator(local.basedir);
  }
  await testMain();
}

class _TolerantComparator extends LocalFileComparator {
  new(Uri basedir) : super(basedir.resolve('_'));

  /// Share of pixels allowed to differ (0.5 %).
  static const _tolerance = 0.005;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= _tolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}

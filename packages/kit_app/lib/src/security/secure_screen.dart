import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Turns the platform's "secure window" on while any [SecureScreen] is
/// visible:
///
/// * **Android** — `FLAG_SECURE`: no screenshots, no screen recording, blank
///   preview in Recent apps. Needs the small handler in `MainActivity.kt`.
/// * **iOS** — screenshots cannot be blocked; [SecureScreen] instead covers
///   the content whenever the app leaves the foreground, so the app
///   switcher shows nothing sensitive.
/// * Other platforms — no-op.
abstract final class ScreenSecurity {
  static const _channel = MethodChannel('kit/screen_security');
  static int _holders = 0;

  static Future<void> _update() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('setSecure', _holders > 0);
    } on MissingPluginException {
      // Handler not added to MainActivity (or running in a test) — ignore.
    }
  }

  static void _acquire() {
    _holders++;
    unawaited(_update());
  }

  static void _release() {
    _holders--;
    unawaited(_update());
  }
}

/// Wrap a page that shows sensitive data (balances, documents, OTPs):
///
/// ```dart
/// GoRoute(path: '/card', builder: (_, _) => const SecureScreen(child: CardPage()));
/// ```
///
/// Opt-in per page: most screens should stay screenshot-friendly.
class SecureScreen extends StatefulWidget {
  const new({required this.child, this.cover, super.key});

  final Widget child;

  /// Shown instead of [child] while the app is in the background (iOS app
  /// switcher). Defaults to a plain box in the background colour.
  final Widget? cover;

  @override
  State<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends State<SecureScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    ScreenSecurity._acquire();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) =>
          setState(() => _hidden = state != AppLifecycleState.resumed),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    ScreenSecurity._release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      if (_hidden)
        Positioned.fill(
          child:
              widget.cover ??
              ColoredBox(
                color:
                    MediaQuery.platformBrightnessOf(context) == Brightness.dark
                    ? const Color(0xFF121212)
                    : const Color(0xFFFFFFFF),
              ),
        ),
    ],
  );
}

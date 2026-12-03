import 'package:meta/meta.dart';

import 'app_version.dart';

/// Whether the installed app must, should, or need not be updated.
enum UpdateRequirement {
  none,

  /// A newer version exists; suggest it once, never block.
  optional,

  /// This version is no longer supported; block until updated.
  required,
}

/// Values the server can change without an app release: feature flags,
/// minimum supported version, store links, messages.
///
/// Expected JSON (all keys optional):
///
/// ```json
/// {
///   "min_version": "1.2.0",
///   "latest_version": "1.4.0",
///   "store_url": "https://play.google.com/store/apps/details?id=…",
///   "flags": { "new_editor": true, "max_notes": 500 }
/// }
/// ```
@immutable
class RemoteConfig {
  const new({
    this.minVersion,
    this.latestVersion,
    this.storeUrl,
    this.flags = const {},
  });

  factory fromJson(Map<String, Object?> json) => RemoteConfig(
    minVersion: json['min_version'] == null
        ? null
        : AppVersion.parse('${json['min_version']}'),
    latestVersion: json['latest_version'] == null
        ? null
        : AppVersion.parse('${json['latest_version']}'),
    storeUrl: json['store_url'] as String?,
    flags: (json['flags'] as Map?)?.cast<String, Object?>() ?? const {},
  );

  /// Built-in defaults: what the app does when it has never reached the
  /// server (or runs in offline mode).
  static const empty = RemoteConfig();

  final AppVersion? minVersion;
  final AppVersion? latestVersion;
  final String? storeUrl;
  final Map<String, Object?> flags;

  /// A boolean feature flag. Unknown or wrong-typed keys return [fallback],
  /// so a typo on the server can never crash the app.
  bool flag(String key, {bool fallback = false}) {
    final value = flags[key];
    return value is bool ? value : fallback;
  }

  /// A numeric setting, e.g. a limit or a timeout in seconds.
  num number(String key, {required num fallback}) {
    final value = flags[key];
    return value is num ? value : fallback;
  }

  UpdateRequirement updateFor(AppVersion installed) {
    if (minVersion != null && installed < minVersion!) {
      return UpdateRequirement.required;
    }
    if (latestVersion != null && installed < latestVersion!) {
      return UpdateRequirement.optional;
    }
    return UpdateRequirement.none;
  }

  Map<String, Object?> toJson() => {
    'min_version': minVersion?.toString(),
    'latest_version': latestVersion?.toString(),
    'store_url': storeUrl,
    'flags': flags,
  };
}

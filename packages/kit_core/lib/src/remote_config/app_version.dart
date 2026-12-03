import 'package:meta/meta.dart';

/// A `major.minor.patch` version that can be compared.
/// Build numbers and pre-release tags (`1.2.3+4`, `1.2.3-beta`) are ignored.
@immutable
class AppVersion implements Comparable<AppVersion> {
  const new(this.major, this.minor, this.patch);

  /// Lenient: missing parts are 0, junk becomes `0.0.0`.
  factory parse(String? value) {
    final core = (value ?? '').split(RegExp('[+-]')).first.trim();
    final parts = core.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    while (parts.length < 3) {
      parts.add(0);
    }
    return AppVersion(parts[0], parts[1], parts[2]);
  }

  final int major;
  final int minor;
  final int patch;

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  bool operator <(AppVersion other) => compareTo(other) < 0;

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}

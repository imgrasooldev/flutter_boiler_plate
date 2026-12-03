import 'package:kit_core/kit_core.dart';
import 'package:test/test.dart';

class _FailingSource implements RemoteConfigSource {
  @override
  Future<Result<RemoteConfig>> fetch() async =>
      const Result.err(NetworkFailure(NetworkFailureKind.offline));
}

void main() {
  group('AppVersion', () {
    test('parses build suffixes and compares numerically', () {
      expect(AppVersion.parse('1.10.0+42'), const AppVersion(1, 10, 0));
      expect(AppVersion.parse('1.9.9') < AppVersion.parse('1.10.0'), isTrue);
    });
  });

  group('RemoteConfig.updateFor', () {
    final config = RemoteConfig.fromJson(const {
      'min_version': '2.0.0',
      'latest_version': '2.3.0',
    });

    test('below minimum → required', () {
      expect(
        config.updateFor(const AppVersion(1, 9, 0)),
        UpdateRequirement.required,
      );
    });
    test('below latest → optional', () {
      expect(
        config.updateFor(const AppVersion(2, 1, 0)),
        UpdateRequirement.optional,
      );
    });
    test('up to date → none', () {
      expect(
        config.updateFor(const AppVersion(2, 3, 0)),
        UpdateRequirement.none,
      );
    });
    test('empty config never asks for an update', () {
      expect(
        RemoteConfig.empty.updateFor(const AppVersion(0, 0, 1)),
        UpdateRequirement.none,
      );
    });
  });

  group('RemoteConfigService', () {
    test('caches a fresh config and serves it on the next start', () async {
      final prefs = InMemoryPreferencesStore();
      final fresh = RemoteConfig.fromJson(const {
        'flags': {'new_editor': true},
      });

      await RemoteConfigService(
        source: StaticRemoteConfigSource(fresh),
        cache: prefs,
      ).refresh();

      final nextStart = RemoteConfigService(
        source: _FailingSource(),
        cache: prefs,
      );
      await nextStart.load();
      await nextStart.refresh(); // offline: keeps the cached copy

      expect(nextStart.current.flag('new_editor'), isTrue);
    });
  });
}

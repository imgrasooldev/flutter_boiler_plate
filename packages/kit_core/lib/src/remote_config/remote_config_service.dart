import 'dart:async';
import 'dart:convert';

import '../logging/app_logger.dart';
import '../result/result.dart';
import '../storage/preferences_store.dart';
import 'remote_config.dart';

/// Where fresh config comes from (an HTTP endpoint, Firebase, a file…).
abstract interface class RemoteConfigSource {
  Future<Result<RemoteConfig>> fetch();
}

/// Serves defaults only. Used in offline mode.
class StaticRemoteConfigSource implements RemoteConfigSource {
  const new([this.config = RemoteConfig.empty]);

  final RemoteConfig config;

  @override
  Future<Result<RemoteConfig>> fetch() async => Result.ok(config);
}

/// Stale-while-revalidate config:
///
/// 1. [load] serves the last cached config instantly (works offline).
/// 2. [refresh] fetches in the background; on success it caches and emits.
/// 3. A failed fetch keeps the old config — the app never loses its flags
///    because the network blinked.
class RemoteConfigService {
  new({
    required this._source,
    required this._cache,
    this.defaults = RemoteConfig.empty,
    this._logger = const SilentLogger(),
  }) : _current = defaults;

  static const _cacheKey = 'kit.remote_config';

  final RemoteConfigSource _source;
  final PreferencesStore _cache;
  final RemoteConfig defaults;
  final AppLogger _logger;

  final _changes = StreamController<RemoteConfig>.broadcast();
  RemoteConfig _current;

  RemoteConfig get current => _current;

  /// Current value first, then every refresh.
  Stream<RemoteConfig> watch() async* {
    yield _current;
    yield* _changes.stream;
  }

  /// Loads the cached copy. Call once at startup, before the first frame.
  Future<void> load() async {
    final cached = await _cache.getString(_cacheKey);
    if (cached == null) return;
    try {
      _emit(
        RemoteConfig.fromJson(
          (jsonDecode(cached) as Map).cast<String, Object?>(),
        ),
      );
    } on FormatException catch (error) {
      _logger.warning('remote config: corrupt cache ignored', error: error);
    }
  }

  Future<Result<RemoteConfig>> refresh() async {
    final result = await _source.fetch();
    switch (result) {
      case Ok(value: final config):
        _emit(config);
        await _cache.setString(_cacheKey, jsonEncode(config.toJson()));
      case Err(:final failure):
        _logger.warning('remote config: refresh failed', error: failure);
    }
    return result;
  }

  Future<void> dispose() => _changes.close();

  void _emit(RemoteConfig config) {
    _current = config;
    if (!_changes.isClosed) _changes.add(config);
  }
}

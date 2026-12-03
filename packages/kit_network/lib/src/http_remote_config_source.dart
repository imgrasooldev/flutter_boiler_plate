import 'package:kit_core/kit_core.dart';

import 'api_client.dart';

/// Fetches [RemoteConfig] from `GET /v1/app-config` (or [path]).
/// Accepts the config at the top level or wrapped in `{"data": …}`.
class HttpRemoteConfigSource implements RemoteConfigSource {
  const new(this._api, {this.path = '/v1/app-config'});

  final ApiClient _api;
  final String path;

  @override
  Future<Result<RemoteConfig>> fetch() => _api.get(
    path,
    decode: (json) {
      final map = (json! as Map).cast<String, Object?>();
      final data = map['data'] is Map ? map['data']! as Map : map;
      return RemoteConfig.fromJson(data.cast<String, Object?>());
    },
  );
}

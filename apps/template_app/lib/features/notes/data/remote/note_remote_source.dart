import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';

import 'note_dto.dart';

/// The notes REST endpoints (`/v1/notes`). Used in online mode only —
/// hybrid mode goes through the generic sync endpoints instead.
class NoteRemoteSource {
  const new(this._api);

  final ApiClient _api;

  static const _path = '/v1/notes';

  Future<Result<List<NoteDto>>> fetchAll() => _api.get(
    _path,
    decode: (json) => [
      for (final item in unwrapData(json)! as List)
        NoteDto.fromJson((item as Map).cast()),
    ],
  );

  /// `PUT` with the client-generated id: creating twice is harmless.
  Future<Result<NoteDto>> upsert(NoteDto note) => _api.put(
    '$_path/${note.id}',
    body: note.toJson(),
    decode: (json) => NoteDto.fromJson(unwrapObject(json)),
  );

  Future<Result<void>> delete(String id) => _api.delete('$_path/$id');
}

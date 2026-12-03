import 'package:uuid/uuid.dart';

/// Creates record ids on the device.
///
/// Ids are generated locally (never by the server), so a record created
/// offline keeps the same id after it syncs.
abstract interface class IdGenerator {
  String newId();
}

/// UUID v7: globally unique and time-ordered, so new rows sort last and
/// database indexes stay compact.
class UuidV7Generator implements IdGenerator {
  const new();

  static const _uuid = Uuid();

  @override
  String newId() => _uuid.v7();
}

/// Predictable ids (`id-1`, `id-2`, …) for tests.
class SequentialIdGenerator implements IdGenerator {
  new({this.prefix = 'id'});

  final String prefix;
  int _next = 0;

  @override
  String newId() => '$prefix-${++_next}';
}

/// How an app moves data between the device and a server.
///
/// In every mode the UI reads from the local database. Only the way data
/// reaches that database changes — which is why one codebase serves all three.
enum DataMode {
  /// Device only. No server, no account. Works forever without internet.
  offline,

  /// Server is the source of truth. Local DB is a read cache; writes need
  /// a connection.
  online,

  /// Local DB is the source of truth. Writes are queued in an outbox and
  /// synced when a connection is available.
  hybrid;

  /// Parses `offline` / `online` / `hybrid`; unknown values fall back to
  /// [offline], the mode that can never break for lack of a server.
  static DataMode parse(String? value) => DataMode.values.firstWhere(
    (mode) => mode.name == value?.trim().toLowerCase(),
    orElse: () => DataMode.offline,
  );

  bool get needsServer => this != DataMode.offline;
  bool get usesOutbox => this == DataMode.hybrid;
}

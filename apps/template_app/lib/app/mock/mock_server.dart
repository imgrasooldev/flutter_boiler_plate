import 'dart:async';
import 'dart:convert';

import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';

const _stateKey = 'debug.mock_server.state';

/// The in-memory backend used when `MOCK_SERVER` is on (or switched on in
/// the debug menu). Its data is kept in preferences, so notes saved "on the
/// server" are still there after a restart.
///
/// Every route of `docs/backend-contract.md` works without code. Routes only
/// your app has go in `handlers:`; they are tried first:
///
/// ```dart
/// handlers: [
///   (request, backend) => request.path == '/v1/orders/checkout'
///       ? const MockResponse.ok({'status': 'paid'})
///       : null,
/// ],
/// ```
Future<MockBackend> openMockBackend(PreferencesStore prefs) async {
  final saved = await prefs.getString(_stateKey);
  return MockBackend(
    initialState: saved == null
        ? null
        : (jsonDecode(saved) as Map).cast<String, Object?>(),
    appConfig: const {
      'flags': {'example_flag': true},
    },
    onChanged: (state) =>
        unawaited(prefs.setString(_stateKey, jsonEncode(state))),
  );
}

/// Forgets everything the mock server stored.
Future<void> clearMockServer(PreferencesStore prefs, MockBackend backend) {
  backend.reset();
  return prefs.remove(_stateKey);
}

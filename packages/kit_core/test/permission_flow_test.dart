import 'package:kit_core/kit_core.dart';
import 'package:test/test.dart';

class _Access implements PermissionAccess {
  new(this.current, {this.afterRequest = PermissionStatus.granted});

  PermissionStatus current;
  final PermissionStatus afterRequest;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<PermissionStatus> status() async => current;

  @override
  Future<PermissionStatus> request() async {
    requests++;
    return current = afterRequest;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

void main() {
  late List<String> dialogs;

  Future<bool> run(_Access access, {bool agree = true}) => ensurePermission(
    access,
    explain: () async {
      dialogs.add('explain');
      return agree;
    },
    offerSettings: () async {
      dialogs.add('settings');
      return agree;
    },
  );

  setUp(() => dialogs = []);

  test('already granted: no dialog at all', () async {
    expect(await run(_Access(PermissionStatus.granted)), isTrue);
    expect(dialogs, isEmpty);
  });

  test('explains before the system dialog', () async {
    final access = _Access(PermissionStatus.denied);
    expect(await run(access), isTrue);
    expect(dialogs, ['explain']);
    expect(access.requests, 1);
  });

  test('"not now" never shows the system dialog', () async {
    final access = _Access(PermissionStatus.denied);
    expect(await run(access, agree: false), isFalse);
    expect(access.requests, 0);
  });

  test('refused for good: offers Settings instead of asking', () async {
    final access = _Access(PermissionStatus.permanentlyDenied);
    expect(await run(access), isFalse);
    expect(dialogs, ['settings']);
    expect(access.requests, 0);
    expect(access.settingsOpened, 1);
  });

  test(
    'refused for good right in the system dialog: offers Settings',
    () async {
      final access = _Access(
        PermissionStatus.denied,
        afterRequest: PermissionStatus.permanentlyDenied,
      );
      expect(await run(access), isFalse);
      expect(dialogs, ['explain', 'settings']);
    },
  );
}

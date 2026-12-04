import 'package:flutter_test/flutter_test.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:template_app/app/app_modules.dart';

void main() {
  List<String> active(DataMode mode) => [
    for (final module in resolveModules(appModules, mode)) module.name,
  ];

  // Tests run without APP_ENV, like a development build, so the developer
  // menu is in; `APP_ENV=production` builds leave it out.
  test('offline: no sign-in, backup instead', () {
    expect(active(DataMode.offline), [
      'onboarding',
      'notes',
      'settings',
      'backup',
      'app_lock',
      'notifications',
      'review',
      'about',
      'debug',
    ]);
  });

  test('online and hybrid: sign-in guard, no file backup', () {
    for (final mode in [DataMode.online, DataMode.hybrid]) {
      expect(active(mode), [
        'onboarding',
        'auth',
        'notes',
        'settings',
        'app_lock',
        'notifications',
        'review',
        'about',
        'debug',
      ]);
    }
  });
}

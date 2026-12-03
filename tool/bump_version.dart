// Bumps the app version in apps/template_app/pubspec.yaml.
//
//   dart run tool/bump_version.dart patch   1.2.3+7 → 1.2.4+8
//   dart run tool/bump_version.dart minor   1.2.3+7 → 1.3.0+8
//   dart run tool/bump_version.dart major   1.2.3+7 → 2.0.0+8
//   dart run tool/bump_version.dart build   1.2.3+7 → 1.2.3+8
//
// The build number always goes up: the stores refuse to reuse one.
import 'dart:io';

const _pubspec = 'apps/template_app/pubspec.yaml';

void main(List<String> args) {
  final part = args.isEmpty ? 'patch' : args.first;
  if (!const {'major', 'minor', 'patch', 'build'}.contains(part)) {
    stderr.writeln(
      'Usage: dart run tool/bump_version.dart major|minor|patch|build',
    );
    exitCode = 64;
    return;
  }

  final file = File(_pubspec);
  final text = file.readAsStringSync();
  final match = RegExp(
    r'^version: (\d+)\.(\d+)\.(\d+)\+(\d+)',
    multiLine: true,
  ).firstMatch(text);
  if (match == null) {
    stderr.writeln('No "version: x.y.z+n" line in $_pubspec.');
    exitCode = 1;
    return;
  }

  var [major, minor, patch, build] = [
    for (var i = 1; i <= 4; i++) int.parse(match[i]!),
  ];
  switch (part) {
    case 'major':
      (major, minor, patch) = (major + 1, 0, 0);
    case 'minor':
      (minor, patch) = (minor + 1, 0);
    case 'patch':
      patch++;
  }
  build++;

  final next = '$major.$minor.$patch+$build';
  file.writeAsStringSync(
    text.replaceRange(match.start, match.end, 'version: $next'),
  );
  stdout.writeln(next);
}

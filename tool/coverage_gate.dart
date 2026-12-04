// Fails when line coverage drops below a minimum.
//
//   dart run melos run test:coverage        # writes coverage/lcov.info files
//   dart run tool/coverage_gate.dart --min 60
//
// Generated code (Drift *.g.dart, l10n) is left out: it is not written by
// hand, so it should not raise or lower the number.
import 'dart:io';

const _generated = ['.g.dart', '.freezed.dart', '/l10n/gen/', '.mocks.dart'];

void main(List<String> args) {
  final minIndex = args.indexOf('--min');
  final minimum = minIndex == -1 ? 60.0 : double.parse(args[minIndex + 1]);

  final reports = [
    for (final root in ['packages', 'apps'])
      if (Directory(root).existsSync())
        for (final package in Directory(root).listSync().whereType<Directory>())
          File('${package.path}/coverage/lcov.info'),
  ].where((file) => file.existsSync()).toList();

  if (reports.isEmpty) {
    stderr.writeln('No coverage/lcov.info found. Run: melos run test:coverage');
    exit(1);
  }

  var totalFound = 0;
  var totalHit = 0;
  for (final report in reports) {
    final (found, hit) = _count(report);
    totalFound += found;
    totalHit += hit;
    final name = report.parent.parent.path.replaceAll(r'\', '/');
    stdout.writeln('${_percent(hit, found).padLeft(7)}  $name');
  }

  final total = totalFound == 0 ? 100.0 : totalHit * 100 / totalFound;
  stdout.writeln(
    '${_percent(totalHit, totalFound).padLeft(7)}  total '
    '(minimum $minimum%)',
  );
  if (total < minimum) {
    stderr.writeln('Coverage is below $minimum%. Add tests for new code.');
    exit(1);
  }
}

(int found, int hit) _count(File report) {
  var found = 0;
  var hit = 0;
  var skip = false;
  for (final line in report.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      final path = line.substring(3).replaceAll(r'\', '/');
      skip = _generated.any(path.contains);
    } else if (!skip && line.startsWith('DA:')) {
      found++;
      if (!line.endsWith(',0')) hit++;
    }
  }
  return (found, hit);
}

String _percent(int hit, int found) =>
    '${(found == 0 ? 100 : hit * 100 / found).toStringAsFixed(1)}%';

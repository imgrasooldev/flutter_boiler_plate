import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kit_catalog/main.dart';
import 'package:kit_catalog/use_cases.dart';
import 'package:widgetbook/widgetbook.dart';

/// `folder/component/use-case`, the way Widgetbook builds its URLs.
Iterable<String> _useCasePaths(
  List<WidgetbookNode> nodes, [
  String prefix = '',
]) sync* {
  for (final node in nodes) {
    final path = '$prefix${node.name.replaceAll(' ', '-').toLowerCase()}';
    if (node is WidgetbookUseCase) {
      yield path;
    } else if (node.children case final children?) {
      yield* _useCasePaths(children, '$path/');
    }
  }
}

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
          ..physicalSize = const Size(1600, 1000)
          ..devicePixelRatio = 1;
    addTearDown(view.reset);
  });

  testWidgets('the catalog lists every widget folder', (tester) async {
    await tester.pumpWidget(const CatalogApp());
    await tester.pumpAndSettle();

    for (final folder in ['Tokens', 'Inputs', 'States', 'Lists']) {
      expect(find.text(folder), findsWidgets);
    }
  });

  testWidgets('a use case opens with its knobs applied', (tester) async {
    await tester.pumpWidget(
      const CatalogApp(initialRoute: '/?path=inputs/appbutton/playground'),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Save'), findsWidgets);
  });

  final paths = _useCasePaths(catalogDirectories).toList();

  test('every widget has at least one use case', () {
    expect(paths.length, greaterThanOrEqualTo(12));
  });

  for (final path in paths) {
    testWidgets('use case $path renders', (tester) async {
      await tester.pumpWidget(CatalogApp(initialRoute: '/?path=$path'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });
  }
}

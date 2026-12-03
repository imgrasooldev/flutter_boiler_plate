import 'package:kit_network/kit_network.dart';
import 'package:test/test.dart';

String id(Map<String, Object?> json) => '${json['id']}';

void main() {
  test('Laravel cursorPaginate', () {
    final page = readPage({
      'data': [
        {'id': 1},
      ],
      'next_cursor': 'abc',
    }, id);
    expect(page.items, ['1']);
    expect(page.nextCursor, 'abc');
  });

  test('FastAPI items + cursor in meta', () {
    final page = readPage({
      'items': [
        {'id': 2},
      ],
      'meta': {'next_cursor': 'xyz'},
    }, id);
    expect(page.nextCursor, 'xyz');
  });

  test('Django REST next link', () {
    final page = readPage({
      'results': [
        {'id': 3},
      ],
      'next': 'https://api.test/v1/x?cursor=cD0x',
    }, id);
    expect(page.nextCursor, 'cD0x');
  });

  test('last page and bare lists have no cursor', () {
    expect(
      readPage({'data': <Object?>[], 'next_cursor': null}, id).isLast,
      isTrue,
    );
    expect(
      readPage([
        {'id': 4},
      ], id).items,
      ['4'],
    );
  });
}

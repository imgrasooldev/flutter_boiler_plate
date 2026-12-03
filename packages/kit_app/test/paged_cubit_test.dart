import 'package:flutter_test/flutter_test.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

void main() {
  test('pages until the last one, keeps items when a page fails', () async {
    final answers = <Result<PageResult<int>>>[
      const Result.ok(PageResult([1, 2], nextCursor: 'b')),
      const Result.err(NetworkFailure(NetworkFailureKind.offline)),
      const Result.ok(PageResult([3])),
    ];
    final cursors = <String?>[];
    final cubit = PagedCubit<int>((cursor) async {
      cursors.add(cursor);
      return answers.removeAt(0);
    });
    addTearDown(cubit.close);

    await cubit.loadMore();
    expect(cubit.state.items, [1, 2]);

    await cubit.loadMore(); // offline
    expect(cubit.state.items, [1, 2]);
    expect(cubit.state.failure, isA<NetworkFailure>());

    await cubit.loadMore(); // retry the same page
    expect(cubit.state.items, [1, 2, 3]);
    expect(cubit.state.hasMore, isFalse);
    expect(cursors, [null, 'b', 'b']);

    await cubit.loadMore(); // nothing more: no call
    expect(cursors, hasLength(3));
  });
}

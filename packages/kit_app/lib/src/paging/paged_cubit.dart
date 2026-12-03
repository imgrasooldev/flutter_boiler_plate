import 'package:bloc/bloc.dart';
import 'package:kit_core/kit_core.dart';
import 'package:meta/meta.dart';

/// Everything an endless list needs to draw itself.
@immutable
class PagedState<T> {
  const new({
    this.items = const [],
    this.nextCursor,
    this.hasMore = true,
    this.isLoading = false,
    this.failure,
  });

  final List<T> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;

  /// The last failed load. Items already shown stay on screen.
  final Failure? failure;

  bool get isFirstLoad => items.isEmpty && isLoading;
  bool get isEmpty => items.isEmpty && !hasMore && failure == null;
}

/// Endless scrolling for any server list, in one line per feature:
///
/// ```dart
/// PagedCubit<Order>((cursor) => orders.fetchPage(cursor: cursor))
/// ```
///
/// * [loadMore] is safe to call on every scroll event: it ignores calls
///   while a page is loading or when there is nothing more.
/// * [refresh] starts over (pull-to-refresh).
/// * A failed page keeps what is already shown; [loadMore] retries it.
class PagedCubit<T> extends Cubit<PagedState<T>> {
  new(this._fetch) : super(PagedState<T>());

  final PageFetcher<T> _fetch;

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    final cursor = state.nextCursor;
    emit(PagedState(items: state.items, nextCursor: cursor, isLoading: true));

    final result = await _fetch(cursor);
    if (isClosed) return;
    emit(switch (result) {
      Ok(value: final page) => PagedState(
        items: [...state.items, ...page.items],
        nextCursor: page.nextCursor,
        hasMore: !page.isLast,
      ),
      Err(:final failure) => PagedState(
        items: state.items,
        nextCursor: cursor,
        failure: failure,
      ),
    });
  }

  Future<void> refresh() async {
    emit(PagedState<T>());
    await loadMore();
  }
}

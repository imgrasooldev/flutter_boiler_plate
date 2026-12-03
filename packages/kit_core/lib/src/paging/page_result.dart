import 'package:meta/meta.dart';

import '../result/result.dart';

/// One page of a long list, plus where the next one starts.
///
/// Cursor-based on purpose: offset paging skips or repeats rows when data
/// changes between requests. For page-number APIs, use the next page number
/// as the cursor (`'2'`, `'3'`…).
@immutable
class PageResult<T> {
  const new(this.items, {this.nextCursor});

  final List<T> items;

  /// `null` when this was the last page.
  final String? nextCursor;

  bool get isLast => nextCursor == null;
}

/// Loads the page that starts at [cursor] (`null` = the first page).
typedef PageFetcher<T> = Future<Result<PageResult<T>>> Function(String? cursor);

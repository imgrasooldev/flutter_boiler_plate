import 'package:material_ui/material_ui.dart';

import '../tokens/space.dart';
import 'app_button.dart';

/// A list that asks for the next page as the user nears the end, with a
/// spinner or a "try again" row at the bottom.
///
/// Stateless about data: feed it from any state holder (e.g. `PagedCubit`).
class PagedListView<T> extends StatelessWidget {
  const new({
    required this.items,
    required this.itemBuilder,
    required this.hasMore,
    required this.isLoading,
    required this.onLoadMore,
    this.errorText,
    this.retryLabel = 'Try again',
    this.padding,
    this.loadMoreThreshold = 5,
    super.key,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final bool hasMore;
  final bool isLoading;
  final VoidCallback onLoadMore;

  /// Shown at the bottom when the last page failed.
  final String? errorText;
  final String retryLabel;
  final EdgeInsetsGeometry? padding;

  /// Start loading when this many items are left below the screen.
  final int loadMoreThreshold;

  bool get _hasFooter => hasMore || errorText != null;

  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: padding,
    itemCount: items.length + (_hasFooter ? 1 : 0),
    itemBuilder: (context, index) {
      if (index >= items.length - loadMoreThreshold &&
          hasMore &&
          !isLoading &&
          errorText == null) {
        // After this frame: never change state during build.
        WidgetsBinding.instance.addPostFrameCallback((_) => onLoadMore());
      }
      if (index < items.length) return itemBuilder(context, items[index]);
      return Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Center(
          child: errorText != null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(errorText!, textAlign: TextAlign.center),
                    Space.gapSm,
                    AppButton.secondary(
                      label: retryLabel,
                      onPressed: onLoadMore,
                    ),
                  ],
                )
              : const CircularProgressIndicator(),
        ),
      );
    },
  );
}

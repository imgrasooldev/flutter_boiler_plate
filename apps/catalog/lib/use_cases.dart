import 'dart:async';

import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The catalog tree: one folder per kind of widget, one component per
/// widget, one use case per state worth looking at. Knobs (right panel)
/// change the text and flags live.
final List<WidgetbookNode> catalogDirectories = [
  WidgetbookFolder(
    name: 'Tokens',
    children: [
      WidgetbookComponent(
        name: 'Colors',
        useCases: [WidgetbookUseCase(name: 'Scheme', builder: _colors)],
      ),
      WidgetbookComponent(
        name: 'Spacing and corners',
        useCases: [WidgetbookUseCase(name: 'Scale', builder: _spacing)],
      ),
      WidgetbookComponent(
        name: 'Typography',
        useCases: [WidgetbookUseCase(name: 'Text theme', builder: _type)],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'Inputs',
    children: [
      WidgetbookComponent(
        name: 'AppButton',
        useCases: [
          WidgetbookUseCase(name: 'Playground', builder: _button),
          WidgetbookUseCase(name: 'All variants', builder: _buttonVariants),
        ],
      ),
      WidgetbookComponent(
        name: 'AppTextField',
        useCases: [WidgetbookUseCase(name: 'Playground', builder: _field)],
      ),
      WidgetbookComponent(
        name: 'confirm()',
        useCases: [WidgetbookUseCase(name: 'Dialog', builder: _confirm)],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'States',
    children: [
      WidgetbookComponent(
        name: 'LoadingView',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: (_) => const LoadingView(),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'EmptyView',
        useCases: [WidgetbookUseCase(name: 'Playground', builder: _empty)],
      ),
      WidgetbookComponent(
        name: 'ErrorView',
        useCases: [WidgetbookUseCase(name: 'Playground', builder: _error)],
      ),
      WidgetbookComponent(
        name: 'OfflineBanner',
        useCases: [WidgetbookUseCase(name: 'Playground', builder: _offline)],
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'Lists',
    children: [
      WidgetbookComponent(
        name: 'PagedListView',
        useCases: [WidgetbookUseCase(name: 'Playground', builder: _paged)],
      ),
    ],
  ),
];

Widget _padded(Widget child) =>
    Padding(padding: const EdgeInsets.all(Space.md), child: child);

// ---------------------------------------------------------------- tokens --

Widget _colors(BuildContext context) {
  final colors = context.colors;
  final swatches = <String, (Color, Color)>{
    'primary': (colors.primary, colors.onPrimary),
    'secondary': (colors.secondary, colors.onSecondary),
    'tertiary': (colors.tertiary, colors.onTertiary),
    'error': (colors.error, colors.onError),
    'surface': (colors.surface, colors.onSurface),
    'surfaceContainer': (colors.surfaceContainer, colors.onSurface),
    'primaryContainer': (colors.primaryContainer, colors.onPrimaryContainer),
  };
  return _padded(
    Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: [
        for (final MapEntry(key: name, value: (background, foreground))
            in swatches.entries)
          Container(
            width: 160,
            height: 72,
            padding: const EdgeInsets.all(Space.sm),
            decoration: BoxDecoration(
              color: background,
              borderRadius: Corners.mdBorder,
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Text(name, style: TextStyle(color: foreground)),
          ),
      ],
    ),
  );
}

Widget _spacing(BuildContext context) {
  const spaces = {
    'xxs': Space.xxs,
    'xs': Space.xs,
    'sm': Space.sm,
    'md': Space.md,
    'lg': Space.lg,
    'xl': Space.xl,
    'xxl': Space.xxl,
  };
  const corners = {'sm': Corners.sm, 'md': Corners.md, 'lg': Corners.lg};
  return _padded(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.sm,
      children: [
        for (final MapEntry(:key, :value) in spaces.entries)
          Row(
            spacing: Space.sm,
            children: [
              SizedBox(width: 48, child: Text('Space.$key')),
              Container(
                width: value,
                height: 16,
                color: context.colors.primary,
              ),
              Text('$value'),
            ],
          ),
        Space.gapMd,
        Row(
          spacing: Space.md,
          children: [
            for (final MapEntry(:key, :value) in corners.entries)
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.colors.primaryContainer,
                  borderRadius: BorderRadius.circular(value),
                ),
                child: Text('Corners.$key'),
              ),
          ],
        ),
      ],
    ),
  );
}

Widget _type(BuildContext context) {
  final text = context.text;
  final styles = {
    'displaySmall': text.displaySmall,
    'headlineMedium': text.headlineMedium,
    'titleLarge': text.titleLarge,
    'titleMedium': text.titleMedium,
    'bodyLarge': text.bodyLarge,
    'bodyMedium': text.bodyMedium,
    'labelLarge': text.labelLarge,
    'labelSmall': text.labelSmall,
  };
  return _padded(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.sm,
      children: [
        for (final MapEntry(:key, :value) in styles.entries)
          Text(key, style: value),
      ],
    ),
  );
}

// ---------------------------------------------------------------- inputs --

Widget _button(BuildContext context) {
  final variant = context.knobs.object.dropdown(
    label: 'Variant',
    options: AppButtonVariant.values,
    labelBuilder: (value) => value.name,
  );
  final enabled = context.knobs.boolean(label: 'Enabled', initialValue: true);
  return _padded(
    AppButton(
      label: context.knobs.string(label: 'Label', initialValue: 'Save'),
      variant: variant,
      icon: context.knobs.boolean(label: 'Icon') ? Icons.check : null,
      isLoading: context.knobs.boolean(label: 'Loading'),
      expand: context.knobs.boolean(label: 'Expand'),
      onPressed: enabled ? () {} : null,
    ),
  );
}

Widget _buttonVariants(BuildContext context) => _padded(
  Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Space.md,
    children: [
      for (final variant in AppButtonVariant.values) ...[
        Text(variant.name, style: context.text.labelLarge),
        Wrap(
          spacing: Space.sm,
          children: [
            AppButton(label: 'Enabled', variant: variant, onPressed: () {}),
            AppButton(label: 'Disabled', variant: variant, onPressed: null),
            AppButton(
              label: 'Loading',
              variant: variant,
              isLoading: true,
              onPressed: () {},
            ),
          ],
        ),
      ],
    ],
  ),
);

Widget _field(BuildContext context) => _padded(
  AppTextField(
    label: context.knobs.string(label: 'Label', initialValue: 'Email'),
    hint: context.knobs.stringOrNull(
      label: 'Hint',
      initialValue: 'name@example.com',
    ),
    obscureText: context.knobs.boolean(label: 'Obscure'),
    maxLines: context.knobs.int.slider(
      label: 'Max lines',
      initialValue: 1,
      min: 1,
      max: 6,
    ),
    validator: context.knobs.boolean(label: 'Show error')
        ? (_) => 'Enter a valid email address'
        : null,
  ),
);

Widget _confirm(BuildContext context) => Center(
  child: AppButton(
    label: 'Open dialog',
    onPressed: () => confirm(
      context,
      title: context.knobs.string(label: 'Title', initialValue: 'Delete note?'),
      message: context.knobs.stringOrNull(
        label: 'Message',
        initialValue: 'This cannot be undone.',
      ),
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      isDestructive: context.knobs.boolean(
        label: 'Destructive',
        initialValue: true,
      ),
    ),
  ),
);

// ---------------------------------------------------------------- states --

Widget _empty(BuildContext context) => EmptyView(
  title: context.knobs.string(label: 'Title', initialValue: 'No notes yet'),
  message: context.knobs.stringOrNull(
    label: 'Message',
    initialValue: 'Tap + to write your first one.',
  ),
  actionLabel: context.knobs.boolean(label: 'Action', initialValue: true)
      ? 'New note'
      : null,
  onAction: () {},
);

Widget _error(BuildContext context) => ErrorView(
  title: context.knobs.string(
    label: 'Title',
    initialValue: 'Something went wrong',
  ),
  message: context.knobs.stringOrNull(
    label: 'Message',
    initialValue: 'Check your connection and try again.',
  ),
  retryLabel: 'Try again',
  onRetry: () {},
);

Widget _offline(BuildContext context) {
  final online = context.knobs.boolean(label: 'Online');
  return OfflineBanner(
    online: Stream.value(online),
    message: context.knobs.string(
      label: 'Message',
      initialValue: 'You are offline. Changes will sync later.',
    ),
    child: const Center(child: Text('Page content')),
  );
}

// ----------------------------------------------------------------- lists --

Widget _paged(BuildContext context) {
  final count = context.knobs.int.slider(
    label: 'Items',
    initialValue: 12,
    max: 50,
  );
  return PagedListView<int>(
    items: List.generate(count, (index) => index),
    itemBuilder: (context, item) => ListTile(title: Text('Item ${item + 1}')),
    hasMore: context.knobs.boolean(label: 'Has more', initialValue: true),
    isLoading: context.knobs.boolean(label: 'Loading more'),
    errorText: context.knobs.boolean(label: 'Load failed')
        ? 'Could not load more'
        : null,
    onLoadMore: () => unawaited(Future<void>.value()),
  );
}

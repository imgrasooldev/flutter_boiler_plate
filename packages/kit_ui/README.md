# kit_ui

Design tokens, theme and shared widgets. Full guide:
[docs/design-system.md](../../docs/design-system.md).

```dart
MaterialApp(
  theme: const AppTheme(seedColor: Color(0xFF3355FF)).light,
  darkTheme: const AppTheme(seedColor: Color(0xFF3355FF)).dark,
);

Padding(
  padding: Space.screen,
  child: Column(children: [
    Text('Title', style: context.text.titleLarge),
    Space.gapMd,
    AppButton(label: 'Save', isLoading: saving, onPressed: save, expand: true),
  ]),
);

if (await confirm(context, title: 'Delete?', confirmLabel: 'Delete', cancelLabel: 'Cancel', isDestructive: true)) {
  …
}
```

| Export | Kind |
|---|---|
| `Space`, `Corners`, `WindowSize`, `maxContentWidth` | tokens |
| `AppTheme` | light/dark Material 3 from a seed |
| `AppButton`, `AppTextField` | inputs |
| `LoadingView`, `EmptyView`, `ErrorView`, `MessageView` | screen states |
| `confirm()` | dialog |
| `context.colors / text / theme / windowSize / showMessage` | extensions |

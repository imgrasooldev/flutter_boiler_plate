# Design system (`kit_ui`)

## Re-brand in one line

```dart
// apps/template_app/lib/app/app.dart
static const _theme = AppTheme(seedColor: Color(0xFF00897B), fontFamily: 'Inter');
```

`AppTheme` builds light and dark Material 3 themes from the seed. Every widget
reads colors from the theme, so nothing else changes.

## Tokens

| Token | Values | Use |
|---|---|---|
| `Space.xxs … xxl` | 2 · 4 · 8 · 16 · 24 · 32 · 48 | padding, gaps |
| `Space.gapSm/Md/Lg/Xl` | `SizedBox` widgets | between `Column`/`Row` children |
| `Space.screen` | `EdgeInsets.all(16)` | page padding |
| `Corners.sm/md/lg` + `…Border` | 8 · 12 · 20 | radius |
| `WindowSize` | compact < 600 ≤ medium < 840 ≤ expanded | layout switches |
| `maxContentWidth` | 720 | readable width on tablets/desktop |

Rule: **no raw numbers or hex colors in features.** If a value is missing, add
a token.

## Context shortcuts

```dart
context.colors.primary
context.text.titleMedium
context.windowSize.isCompact
context.showMessage('Saved');                 // replaces the current snackbar
context.showMessage('Failed', isError: true);
```

## Widgets

| Widget | Notes |
|---|---|
| `AppButton` / `AppButton.secondary` | `isLoading` shows a spinner **and** blocks taps; `expand: true` for full width |
| `AppTextField` | label, validator, multi-line, validates on interaction |
| `LoadingView` | first load of a screen |
| `EmptyView` | icon + title + message + optional action |
| `ErrorView` | same layout, with retry |
| `confirm(context, …)` | returns `true` only on explicit confirmation; `isDestructive` paints it red |

## Adaptive layout

`HomeShell` shows a `NavigationBar` on phones and a `NavigationRail` on wider
windows. Content is centred and capped at `maxContentWidth`.

## Material import

Flutter 3.47+ moved Material to its own package. Always:

```dart
import 'package:material_ui/material_ui.dart';
```

## Accessibility checklist

- [ ] Every icon-only button has a `tooltip`
- [ ] Text uses theme styles (scales with system font size)
- [ ] Tested with Urdu (RTL) — `Settings → Language → اردو`
- [ ] Touch targets ≥ 48 px (buttons enforce this via the theme)

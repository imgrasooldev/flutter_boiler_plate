import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/presentation/appearance_cubit.dart';
import '../l10n/l10n.dart';
import 'di/injector.dart';
import 'shell/update_gate.dart';

/// Root widget. Re-brand the whole app by changing [_theme]'s seed color.
class App extends StatelessWidget {
  const new({super.key});

  /// Change the seed (e.g. `AppTheme(seedColor: Color(0xFF00897B))`) to
  /// re-brand every screen.
  static const _theme = AppTheme();

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: di<AppearanceCubit>(),
    child: BlocBuilder<AppearanceCubit, AppearanceState>(
      builder: (context, appearance) => MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: _theme.light,
        darkTheme: _theme.dark,
        themeMode: appearance.themeMode,
        locale: appearance.locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: di<GoRouter>(),
        builder: (context, child) => _AppFrame(child: child!),
      ),
    ),
  );
}

/// App-wide layers above every page, outermost first: forced/optional
/// update, module wrappers (app lock…), then the offline strip (only when
/// the app talks to a server).
class _AppFrame extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Dates, numbers and the API's Accept-Language follow the app language.
    Intl.defaultLocale = Localizations.localeOf(context).toLanguageTag();
    final mode = di<AppConfig>().dataMode;
    final page = mode.needsServer
        ? OfflineBanner(
            online: di<ConnectivityMonitor>().watchOnline(),
            message: mode.usesOutbox
                ? context.l10n.offlineBannerHybrid
                : context.l10n.offlineBannerOnline,
            child: child,
          )
        : child;

    return UpdateGate(
      config: di(),
      installed: di(),
      child: di<ActiveModules>().wrap(di, page),
    );
  }
}

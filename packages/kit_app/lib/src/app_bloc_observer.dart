import 'package:bloc/bloc.dart';
import 'package:kit_core/kit_core.dart';

/// Logs every bloc error, and state changes when [verbose] is on.
class AppBlocObserver extends BlocObserver {
  const new(this._logger, {this.verbose = false});

  final AppLogger _logger;
  final bool verbose;

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (verbose) {
      _logger.debug('${bloc.runtimeType}: ${change.nextState.runtimeType}');
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _logger.error(
      '${bloc.runtimeType} failed',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }
}

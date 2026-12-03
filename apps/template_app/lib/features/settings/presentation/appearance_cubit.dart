import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/appearance_repository.dart';

class AppearanceState extends Equatable {
  const new({this.themeMode = ThemeMode.system, this.locale});

  final ThemeMode themeMode;

  /// `null` = device language.
  final Locale? locale;

  @override
  List<Object?> get props => [themeMode, locale];
}

/// App-wide theme and language. Provided above `MaterialApp`, so a change
/// re-themes / re-translates every screen instantly.
class AppearanceCubit extends Cubit<AppearanceState> {
  new(this._repository) : super(const AppearanceState());

  final AppearanceRepository _repository;

  Future<void> load() async => emit(
    AppearanceState(
      themeMode: await _repository.readThemeMode(),
      locale: await _repository.readLocale(),
    ),
  );

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(AppearanceState(themeMode: mode, locale: state.locale));
    await _repository.saveThemeMode(mode);
  }

  Future<void> setLocale(Locale? locale) async {
    emit(AppearanceState(themeMode: state.themeMode, locale: locale));
    await _repository.saveLocale(locale);
  }
}

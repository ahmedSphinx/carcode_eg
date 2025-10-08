part of 'app_bloc.dart';

abstract class AppEvent extends Equatable {
  const AppEvent();

  @override
  List<Object?> get props => [];
}

class AppStarted extends AppEvent {
  const AppStarted();
}

class AppSetThemeMode extends AppEvent {
  final ThemeMode mode;
  const AppSetThemeMode(this.mode);

  @override
  List<Object?> get props => [mode];
}

class AppSetLocale extends AppEvent {
  final Locale locale;
  const AppSetLocale(this.locale);

  @override
  List<Object?> get props => [locale.languageCode, locale.countryCode];
}

class AppSetOnboardingSeen extends AppEvent {
  final bool seen;
  const AppSetOnboardingSeen(this.seen);

  @override
  List<Object?> get props => [seen];
}

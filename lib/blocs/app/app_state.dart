part of 'app_bloc.dart';

class AppState extends Equatable {
  final ThemeMode themeMode;
  final Locale locale;
  final bool seenOnboarding;

  const AppState({
    required this.themeMode,
    required this.locale,
    required this.seenOnboarding,
  });

  AppState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool? seenOnboarding,
  }) {
    return AppState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      seenOnboarding: seenOnboarding ?? this.seenOnboarding,
    );
  }

  @override
  List<Object?> get props => [themeMode, locale.languageCode, locale.countryCode, seenOnboarding];
}

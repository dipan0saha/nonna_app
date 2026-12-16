import 'package:flutter/material.dart';

/// Supported locales for the application (English only).
class L10n {
  L10n._();

  static const List<Locale> all = [Locale('en')];

  static const Locale fallback = Locale('en');

  static String getLocaleName(Locale locale) {
    if (locale.languageCode == 'en') {
      return 'English';
    }
    return locale.languageCode;
  }

  static String getNativeLocaleName(Locale locale) {
    return getLocaleName(locale);
  }

  static bool isSupported(Locale locale) {
    return locale.languageCode == 'en';
  }

  static Locale? localeResolutionCallback(
    Locale? locale,
    Iterable<Locale> supportedLocales,
  ) {
    if (locale == null) {
      return fallback;
    }

    for (final supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode &&
          supportedLocale.countryCode == locale.countryCode) {
        return supportedLocale;
      }
    }

    for (final supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return supportedLocale;
      }
    }

    return fallback;
  }

  static Locale? fromLanguageCode(String? code) {
    if (code == null) return null;
    if (code == 'en') return const Locale('en');
    return fallback;
  }
}

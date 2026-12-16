import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nonna_app/core/di/network_status_notifier.dart';
import 'package:nonna_app/core/di/providers.dart';
import 'package:nonna_app/core/themes/app_theme.dart';
import 'package:nonna_app/flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nonna_app/l10n/l10n.dart';

class _AlwaysOnlineNotifier extends NetworkStatusNotifier {
  @override
  bool build() => true;
}

const _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// MaterialApp harness matching [main.dart] localization + light theme for widget tests.
Widget localizedMaterialApp({Widget? home, Widget? body}) {
  assert(home != null || body != null);
  return ProviderScope(
    overrides: [isOnlineProvider.overrideWith(_AlwaysOnlineNotifier.new)],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      locale: const Locale('en'),
      localizationsDelegates: _delegates,
      supportedLocales: L10n.all,
      home: home ?? Scaffold(body: body),
    ),
  );
}

/// Router variant for tiles that call [GoRouter] navigation in tests.
Widget localizedMaterialAppRouter({required GoRouter routerConfig}) {
  return ProviderScope(
    overrides: [isOnlineProvider.overrideWith(_AlwaysOnlineNotifier.new)],
    child: MaterialApp.router(
      theme: AppTheme.lightTheme,
      locale: const Locale('en'),
      localizationsDelegates: _delegates,
      supportedLocales: L10n.all,
      routerConfig: routerConfig,
    ),
  );
}

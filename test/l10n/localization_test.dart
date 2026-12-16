import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonna_app/flutter_gen/gen_l10n/app_localizations.dart';
import 'package:nonna_app/l10n/l10n.dart';

import '../helpers/pump_localized_app.dart';

void main() {
  group('L10n', () {
    test('supports English only', () {
      expect(L10n.all, equals([const Locale('en')]));
      expect(L10n.fallback, const Locale('en'));
    });

    test('getLocaleName returns English for en', () {
      expect(L10n.getLocaleName(const Locale('en')), 'English');
    });

    test('isSupported accepts en only', () {
      expect(L10n.isSupported(const Locale('en')), isTrue);
      expect(L10n.isSupported(const Locale('es')), isFalse);
      expect(L10n.isSupported(const Locale('fr')), isFalse);
    });

    test('fromLanguageCode maps en and falls back otherwise', () {
      expect(L10n.fromLanguageCode('en'), const Locale('en'));
      expect(L10n.fromLanguageCode('es'), L10n.fallback);
      expect(L10n.fromLanguageCode(null), isNull);
    });

    test('localeResolutionCallback falls back for unsupported locale', () {
      final result = L10n.localeResolutionCallback(
        const Locale('es'),
        L10n.all,
      );
      expect(result, L10n.fallback);
    });
  });

  group('AppLocalizations', () {
    testWidgets('loads English strings', (tester) async {
      await tester.pumpWidget(
        localizedMaterialApp(
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context);
              return Text(l10n.appTitle);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nonna'), findsOneWidget);
    });
  });
}

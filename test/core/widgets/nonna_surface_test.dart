import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nonna_app/core/themes/app_theme.dart';
import 'package:nonna_app/core/widgets/nonna_surface.dart';

void main() {
  group('NonnaSurface', () {
    testWidgets('content variant uses sage gradient and outline border', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: NonnaSurface(
              variant: NonnaSurfaceVariant.content,
              child: Text('inside'),
            ),
          ),
        ),
      );

      final context = tester.element(find.text('inside'));
      final decoration = NonnaSurface.decorationFor(
        context,
        NonnaSurfaceVariant.content,
      );

      expect(decoration.gradient, isA<LinearGradient>());
      final gradient = decoration.gradient! as LinearGradient;
      expect(gradient.colors.length, 2);
      expect(decoration.border, isA<Border>());
      expect(
        (decoration.border as Border).top.color,
        Theme.of(context).colorScheme.outline,
      );
    });

    testWidgets('outline variant has no gradient', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: NonnaSurface(
              variant: NonnaSurfaceVariant.outline,
              child: Text('outline'),
            ),
          ),
        ),
      );

      final context = tester.element(find.text('outline'));
      final decoration = NonnaSurface.decorationFor(
        context,
        NonnaSurfaceVariant.outline,
      );

      expect(decoration.gradient, isNull);
      expect(decoration.color, Theme.of(context).colorScheme.surface);
    });
  });
}

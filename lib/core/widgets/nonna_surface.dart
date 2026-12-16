import 'package:flutter/material.dart';

import 'package:nonna_app/core/themes/app_metrics.dart';
import 'package:nonna_app/core/themes/nonna_theme_extension.dart';

/// Visual variants for branded content surfaces (home tiles, hero cards, etc.).
enum NonnaSurfaceVariant {
  /// Sage tint gradient + outline (default home tile / hero look).
  content,

  /// Stronger sage emphasis (e.g. born welcome banner).
  prominent,

  /// Flat surface with outline only (nested panels).
  outline,
}

/// Shared card/surface chrome matching [FirstRunHeroCard] — controlled globally.
class NonnaSurface extends StatelessWidget {
  const NonnaSurface({
    super.key,
    required this.child,
    this.variant = NonnaSurfaceVariant.content,
    this.margin,
    this.padding,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final NonnaSurfaceVariant variant;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Clip clipBehavior;

  /// Builds the decoration for [variant] (used by widget + tests).
  static BoxDecoration decorationFor(
    BuildContext context,
    NonnaSurfaceVariant variant,
  ) {
    final nonna = context.nonnaTheme;
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppMetrics.surfaceRadius);

    switch (variant) {
      case NonnaSurfaceVariant.content:
        return BoxDecoration(
          gradient: LinearGradient(colors: [nonna.sageTint, cs.surface]),
          borderRadius: radius,
          border: Border.all(color: cs.outline),
        );
      case NonnaSurfaceVariant.prominent:
        return BoxDecoration(
          gradient: LinearGradient(
            colors: [
              nonna.sageTint.withValues(alpha: 0.85),
              nonna.sageTint.withValues(alpha: 0.35),
              cs.surface,
            ],
            stops: const [0.0, 0.45, 1.0],
          ),
          borderRadius: radius,
          border: Border.all(color: nonna.sageDark.withValues(alpha: 0.35)),
        );
      case NonnaSurfaceVariant.outline:
        return BoxDecoration(
          color: cs.surface,
          borderRadius: radius,
          border: Border.all(color: cs.outline),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedMargin = margin ?? AppMetrics.surfaceMargin;
    final resolvedPadding = padding ?? AppMetrics.surfacePaddingInsets;

    return Container(
      margin: resolvedMargin,
      clipBehavior: clipBehavior,
      decoration: decorationFor(context, variant),
      padding: resolvedPadding,
      child: child,
    );
  }
}

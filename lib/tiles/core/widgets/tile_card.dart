import 'package:flutter/material.dart';

import 'package:nonna_app/core/widgets/nonna_surface.dart';

/// Home (and shared) tile shell — branded surface matching first-run hero cards.
class TileCard extends StatelessWidget {
  const TileCard({super.key, required this.child, this.margin, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return NonnaSurface(
      variant: NonnaSurfaceVariant.content,
      margin: margin,
      padding: padding ?? EdgeInsets.zero,
      child: child,
    );
  }
}

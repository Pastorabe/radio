import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Verre dépoli : le contenu situé derrière reste visible, flouté et ravivé.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;

  /// Opacité de la teinte. En dessous de 0,6, le texte blanc devient
  /// difficile à lire sur fond clair.
  final double opacity;

  const GlassPanel({
    super.key,
    required this.child,
    required this.borderRadius,
    this.opacity = 0.62,
  });

  // Plus violet que AppTheme.ink, qui vire au gris une fois transparent.
  static const _tint = Color(0xFF3F1259);

  // Saturation x1,7 : sans elle, le flou rend les couleurs ternes.
  static const _vivid = ColorFilter.matrix([
    1.551, -0.501, -0.050, 0, 0, //
    -0.149, 1.199, -0.050, 0, 0, //
    -0.149, -0.501, 1.650, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final tint = MediaQuery.highContrastOf(context) ? 1.0 : opacity;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          // Ombre dehors seulement : dessous, elle salirait le verre.
          BoxShadow(
            color: AppTheme.ink.withValues(alpha: 0.28),
            blurRadius: 18,
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.compose(
            outer: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            inner: _vivid,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _tint.withValues(alpha: tint),
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: Material(type: MaterialType.transparency, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

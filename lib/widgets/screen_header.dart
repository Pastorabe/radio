import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Titre d'écran ; il défile avec le contenu.
class ScreenHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;

  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTheme.display(subtitle == null ? 24 : 19);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 14)],
          Expanded(
            // Les deux lignes gardent la même taille, même sur petit écran.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: style),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(subtitle!, style: style),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Message centré : liste vide, erreur ou chargement.
class ScreenMessage extends StatelessWidget {
  final String text;
  final IconData icon;

  const ScreenMessage({super.key, required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
      child: Column(
        children: [
          Icon(icon, size: 40, color: AppTheme.primaryColor),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTheme.body(16, color: AppTheme.muted),
          ),
        ],
      ),
    );
  }
}

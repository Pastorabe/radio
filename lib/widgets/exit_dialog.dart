import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Demande confirmation avant de fermer l'application.
Future<bool> confirmExit(BuildContext context) async {
  final shape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  final leave = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Hiala ve?', style: AppTheme.display(22)),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(88, 48),
            shape: shape,
          ),
          onPressed: () => Navigator.pop(context, false),
          child: Text('Tsia',
              style: AppTheme.body(16,
                  color: AppTheme.primaryColor, weight: 700)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(88, 48),
            shape: shape,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text('Eny',
              style: AppTheme.body(16, color: Colors.white, weight: 700)),
        ),
      ],
    ),
  );
  return leave ?? false;
}

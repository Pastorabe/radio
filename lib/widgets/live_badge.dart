import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// « En direct » en surbrillance, suivi de la ville de la station.
class LiveBadge extends StatelessWidget {
  final String city;
  final double fontSize;
  final MainAxisAlignment alignment;
  final Color cityColor;

  const LiveBadge({
    super.key,
    required this.city,
    this.fontSize = 13,
    this.alignment = MainAxisAlignment.start,
    this.cityColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignment,
      children: [
        // Se réduit plutôt que de déborder si la place manque.
        Flexible(
          flex: 3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: fontSize * 0.55, vertical: fontSize * 0.1),
              decoration: BoxDecoration(
                color: AppTheme.onAir,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                'En direct',
                style: AppTheme.body(fontSize, weight: 800),
              ),
            ),
          ),
        ),
        if (city.isNotEmpty) ...[
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Text(
              city,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(fontSize, color: cityColor, weight: 600),
            ),
          ),
        ],
      ],
    );
  }
}

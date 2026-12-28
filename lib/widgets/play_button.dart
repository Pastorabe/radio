import 'package:flutter/material.dart';

/// Bouton lecture/pause, entouré d'un anneau pendant le chargement.
class PlayButton extends StatelessWidget {
  final bool isPlaying;
  final bool isBusy;
  final double size;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  const PlayButton({
    super.key,
    required this.isPlaying,
    required this.isBusy,
    required this.onPressed,
    required this.background,
    required this.foreground,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final label = isBusy
        ? 'Chargement, toucher pour arrêter'
        : isPlaying
            ? 'Pause'
            : 'Écouter';
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Material(
            color: background,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              tooltip: label,
              padding: EdgeInsets.zero,
              onPressed: onPressed,
              icon: Icon(
                isBusy
                    ? Icons.stop_rounded
                    : isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                size: size * 0.58,
                color: foreground,
              ),
            ),
          ),
          if (isBusy)
            IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: foreground,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Icône affichée quand un visuel manque ou ne se charge pas.
class LogoFallback extends StatelessWidget {
  final IconData icon;
  const LogoFallback({super.key, this.icon = Icons.cell_tower_rounded});

  @override
  Widget build(BuildContext context) => Center(
        child: Icon(icon, color: Theme.of(context).primaryColor, size: 28),
      );
}

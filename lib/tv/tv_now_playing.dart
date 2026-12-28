import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/audio_service.dart';
import '../services/station_playback.dart';
import '../services/station_service.dart';
import '../theme/app_theme.dart';
import '../widgets/full_player.dart' show isOnAir, playerStatus;
import '../widgets/live_badge.dart';
import '../widgets/marquee_text.dart';
import '../widgets/play_button.dart' show LogoFallback;
import '../widgets/signal_arcs.dart';
import 'tv_focusable.dart';

/// Panneau de gauche : ce qui passe à l'antenne et ses commandes.
class TvNowPlaying extends StatelessWidget {
  const TvNowPlaying({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioService>(
      builder: (context, audio, _) {
        final hasTrack = audio.currentUrl != null;
        final emitting = audio.isPlaying && !audio.isBusy;
        return Stack(
          children: [
            Positioned.fill(
              child: SignalArcs(
                active: emitting,
                origin: const Alignment(0, -0.42),
                color: emitting ? AppTheme.onAir : AppTheme.lilac,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(48, 28, 32, 28),
              child: Column(
                children: [
                  Expanded(child: _Artwork(url: audio.currentImageUrl ?? '')),
                  const SizedBox(height: 16),
                  MarqueeText(
                    audio.currentTitle ?? 'Foibe Loterana',
                    textAlign: TextAlign.center,
                    style: AppTheme.display(24, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 28,
                    child: isOnAir(audio)
                        ? LiveBadge(
                            city: audio.currentSubtitle ?? '',
                            fontSize: 16,
                            alignment: MainAxisAlignment.center,
                          )
                        : Text(
                            hasTrack
                                ? playerStatus(audio)
                                : 'Choisissez une station ou un podcast',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.body(16, color: AppTheme.lilac),
                          ),
                  ),
                  if (audio.currentType == AudioType.podcast)
                    const _Progress()
                  else
                    const SizedBox(height: 14),
                  if (hasTrack) _Controls(audio: audio),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Artwork extends StatelessWidget {
  final String url;
  const _Artwork({required this.url});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final side = box.biggest.shortestSide.clamp(0.0, 260.0);
        return Center(
          child: Container(
            width: side,
            height: side,
            padding: EdgeInsets.all(url.isEmpty ? 0 : side * 0.15),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: url.isEmpty
                ? Image.asset('assets/images/foibe.png', fit: BoxFit.contain)
                : CachedNetworkImage(
                    imageUrl: url,
                    memCacheWidth: 900,
                    fit: BoxFit.contain,
                    errorWidget: (_, __, ___) => const LogoFallback(),
                  ),
          ),
        );
      },
    );
  }
}

class _Controls extends StatelessWidget {
  final AudioService audio;
  const _Controls({required this.audio});

  @override
  Widget build(BuildContext context) {
    final stations = context.watch<StationService>().stations;
    final isPodcast = audio.currentType == AudioType.podcast;
    final playLabel = audio.isBusy
        ? 'Arrêter'
        : audio.isPlaying
            ? 'Pause'
            : 'Écouter';

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RoundButton(
              icon: isPodcast
                  ? Icons.replay_10_rounded
                  : Icons.skip_previous_rounded,
              label: isPodcast ? 'Reculer de 10 secondes' : 'Station précédente',
              onPressed: () => isPodcast
                  ? audio.seekBy(const Duration(seconds: -10))
                  : audio.playAdjacentStation(stations, -1),
            ),
            const SizedBox(width: 16),
            _RoundButton(
              size: 68,
              background: AppTheme.primaryColor,
              busy: audio.isBusy,
              icon: audio.isBusy
                  ? Icons.stop_rounded
                  : audio.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
              label: playLabel,
              onPressed: audio.toggle,
            ),
            const SizedBox(width: 16),
            _RoundButton(
              icon:
                  isPodcast ? Icons.forward_30_rounded : Icons.skip_next_rounded,
              label: isPodcast ? 'Avancer de 30 secondes' : 'Station suivante',
              onPressed: () => isPodcast
                  ? audio.seekBy(const Duration(seconds: 30))
                  : audio.playAdjacentStation(stations, 1),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RoundButton(
              size: 40,
              icon: Icons.volume_down_rounded,
              label: 'Baisser le volume',
              onPressed: () => audio.changeVolume(-0.1),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 130,
              child: LinearProgressIndicator(
                value: audio.volume,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                color: Colors.white,
                backgroundColor: Colors.white24,
                semanticsLabel: 'Volume',
              ),
            ),
            const SizedBox(width: 12),
            _RoundButton(
              size: 40,
              icon: Icons.volume_up_rounded,
              label: 'Augmenter le volume',
              onPressed: () => audio.changeVolume(0.1),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final double size;
  final Color background;
  final bool busy;

  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 52,
    this.background = Colors.white12,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      label: label,
      onPressed: onPressed,
      background: background,
      borderRadius: BorderRadius.circular(size / 2),
      builder: (context, foreground) => SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Icon(icon, size: size * 0.58, color: foreground),
            if (busy)
              Padding(
                padding: const EdgeInsets.all(3),
                child: CircularProgressIndicator(
                    strokeWidth: 3, color: foreground),
              ),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress();

  String _format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final rest = '${two(d.inMinutes.remainder(60))}:${two(d.inSeconds.remainder(60))}';
    return d.inHours > 0 ? '${d.inHours}:$rest' : rest;
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioService>();
    final style = AppTheme.body(14, color: AppTheme.lilac);
    return StreamBuilder<Duration>(
      stream: audio.positionStream,
      builder: (context, snapshot) {
        final total = audio.duration ?? Duration.zero;
        final position = snapshot.data ?? audio.position;
        final ratio = total > Duration.zero
            ? (position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
            : 0.0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Text(_format(position), style: style),
              const SizedBox(width: 12),
              Expanded(
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(3),
                  color: Colors.white,
                  backgroundColor: Colors.white24,
                ),
              ),
              const SizedBox(width: 12),
              Text(_format(total), style: style),
            ],
          ),
        );
      },
    );
  }
}

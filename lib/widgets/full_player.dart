import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../services/audio_service.dart';
import '../services/station_service.dart';
import '../theme/app_theme.dart';
import 'glass_panel.dart';
import 'live_badge.dart';
import 'marquee_text.dart';
import 'play_button.dart';
import 'signal_arcs.dart';

Future<void> showFullPlayer(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (_) => AnnotatedRegion<SystemUiOverlayStyle>(
      // Fond sombre : icônes système claires.
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: const GlassPanel(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        opacity: 0.7,
        child: FullPlayer(),
      ),
    ),
  );
}

/// Vrai quand une radio est réellement en cours de diffusion.
bool isOnAir(AudioService audio) =>
    audio.currentType == AudioType.radio &&
    audio.isPlaying &&
    !audio.isBusy &&
    !audio.hasError;

/// Texte d'état commun aux deux lecteurs, hors direct (voir LiveBadge).
String playerStatus(AudioService audio) {
  final isRadio = audio.currentType == AudioType.radio;
  if (audio.hasError) return 'Lecture impossible. Vérifiez la connexion.';
  if (audio.isBusy) return isRadio ? 'Connexion à la station…' : 'Chargement…';
  return audio.currentSubtitle ?? '';
}

class FullPlayer extends StatelessWidget {
  const FullPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioService>(
      builder: (context, audio, _) {
        final isPodcast = audio.currentType == AudioType.podcast;
        final emitting = audio.isPlaying && !audio.isBusy;

        return Stack(
          children: [
            Positioned.fill(
              child: SignalArcs(
                active: emitting,
                origin: const Alignment(0, -0.35),
                color: emitting ? AppTheme.onAir : AppTheme.lilac,
              ),
            ),
            SafeArea(
              top: false,
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              tooltip: 'Réduire le lecteur',
                              color: Colors.white,
                              iconSize: 34,
                              icon:
                                  const Icon(Icons.keyboard_arrow_down_rounded),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          _Artwork(url: audio.currentImageUrl ?? ''),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Column(
                              children: [
                                MarqueeText(
                                  audio.currentTitle ?? 'Aucune lecture',
                                  textAlign: TextAlign.center,
                                  style:
                                      AppTheme.display(24, color: Colors.white),
                                ),
                                const SizedBox(height: 10),
                                if (isOnAir(audio))
                                  LiveBadge(
                                    city: audio.currentSubtitle ?? '',
                                    fontSize: 16,
                                    alignment: MainAxisAlignment.center,
                                  )
                                else
                                  Text(
                                    playerStatus(audio),
                                    textAlign: TextAlign.center,
                                    style: AppTheme.body(16,
                                        color: AppTheme.lilac),
                                  ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              if (isPodcast) const _PodcastProgress(),
                              isPodcast
                                  ? _PodcastControls(audio: audio)
                                  : _RadioControls(audio: audio),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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
    final side = (MediaQuery.sizeOf(context).height * 0.32).clamp(140.0, 300.0);
    return Container(
      width: side,
      height: side,
      // Laisse le visuel carré entier à l'intérieur du cercle.
      padding: EdgeInsets.all(side * 0.15),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: url.isEmpty
          ? const LogoFallback()
          : CachedNetworkImage(
              imageUrl: url,
              memCacheWidth: 900,
              fit: BoxFit.contain,
              errorWidget: (_, __, ___) => const LogoFallback(),
            ),
    );
  }
}

class _RadioControls extends StatelessWidget {
  final AudioService audio;
  const _RadioControls({required this.audio});

  @override
  Widget build(BuildContext context) {
    final stations = context.watch<StationService>().stations;
    final index = stations.indexWhere((s) => s.streamUrl == audio.currentUrl);
    final canSwitch = index >= 0 && stations.length > 1;

    void go(int step) {
      final next = stations[(index + step) % stations.length];
      audio.playRadio(next.streamUrl,
          title: next.name, subtitle: next.category, imageUrl: next.logo);
    }

    return _ControlRow(
      audio: audio,
      leading: _SideButton(
        icon: Icons.skip_previous_rounded,
        label: 'Station précédente',
        onPressed: canSwitch ? () => go(-1) : null,
      ),
      trailing: _SideButton(
        icon: Icons.skip_next_rounded,
        label: 'Station suivante',
        onPressed: canSwitch ? () => go(1) : null,
      ),
    );
  }
}

class _PodcastControls extends StatelessWidget {
  final AudioService audio;
  const _PodcastControls({required this.audio});

  @override
  Widget build(BuildContext context) {
    return _ControlRow(
      audio: audio,
      leading: _SideButton(
        icon: Icons.replay_10_rounded,
        label: 'Reculer de 10 secondes',
        onPressed: () => audio.seekBy(const Duration(seconds: -10)),
      ),
      trailing: _SideButton(
        icon: Icons.forward_30_rounded,
        label: 'Avancer de 30 secondes',
        onPressed: () => audio.seekBy(const Duration(seconds: 30)),
      ),
    );
  }
}

class _ControlRow extends StatelessWidget {
  final AudioService audio;
  final Widget leading;
  final Widget trailing;

  const _ControlRow({
    required this.audio,
    required this.leading,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        leading,
        const SizedBox(width: 24),
        PlayButton(
          size: 84,
          isPlaying: audio.isPlaying,
          isBusy: audio.isBusy,
          background: Colors.white,
          foreground: AppTheme.primaryColor,
          onPressed: audio.toggle,
        ),
        const SizedBox(width: 24),
        trailing,
      ],
    );
  }
}

class _SideButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _SideButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: label,
        iconSize: 40,
        color: Colors.white,
        disabledColor: Colors.white30,
        icon: Icon(icon),
        onPressed: onPressed,
      );
}

class _PodcastProgress extends StatefulWidget {
  const _PodcastProgress();

  @override
  State<_PodcastProgress> createState() => _PodcastProgressState();
}

class _PodcastProgressState extends State<_PodcastProgress> {
  double? _dragging;

  String _format(double milliseconds) {
    final d = Duration(milliseconds: milliseconds.round());
    String two(int n) => n.toString().padLeft(2, '0');
    final minutes = two(d.inMinutes.remainder(60));
    final seconds = two(d.inSeconds.remainder(60));
    return d.inHours > 0
        ? '${d.inHours}:$minutes:$seconds'
        : '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.read<AudioService>();
    return StreamBuilder<Duration>(
      stream: audio.positionStream,
      builder: (context, snapshot) {
        final max = (audio.duration ?? Duration.zero).inMilliseconds.toDouble();
        final position = (snapshot.data ?? audio.position).inMilliseconds;
        final value = (_dragging ?? position.toDouble()).clamp(0.0, max);
        final times = AppTheme.body(14, color: AppTheme.lilac);
        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.white,
                inactiveTrackColor: Colors.white24,
                thumbColor: Colors.white,
                trackHeight: 4,
              ),
              child: Slider(
                value: value,
                max: max > 0 ? max : 1,
                semanticFormatterCallback: _format,
                onChanged:
                    max > 0 ? (v) => setState(() => _dragging = v) : null,
                onChangeEnd: (v) async {
                  await audio.seek(Duration(milliseconds: v.round()));
                  if (mounted) setState(() => _dragging = null);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(
                children: [
                  Expanded(child: Text(_format(value), style: times)),
                  Expanded(
                    child: Text(_format(max),
                        style: times, textAlign: TextAlign.end),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

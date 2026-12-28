import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/station.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import 'live_badge.dart';
import 'play_button.dart';
import 'signal_arcs.dart';
import 'station_slides.dart';

class StationCard extends StatelessWidget {
  final RadioStation station;

  const StationCard({super.key, required this.station});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioService>(
      builder: (context, audio, _) {
        final isCurrent = audio.currentType == AudioType.radio &&
            audio.currentUrl == station.streamUrl;
        final isBusy = isCurrent && audio.isBusy;
        final isPlaying = isCurrent && audio.isPlaying;
        final onAir = isPlaying || isBusy;

        void toggle() => isCurrent
            ? audio.toggle()
            : audio.playRadio(
                station.streamUrl,
                title: station.name,
                subtitle: station.category,
                imageUrl: station.logo,
              );

        final secondary = onAir ? AppTheme.lilac : AppTheme.muted;

        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: toggle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 168,
                  child: StationSlides(
                    station: station,
                    logoPadding: const EdgeInsets.fromLTRB(28, 20, 28, 24),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                  color: onAir ? AppTheme.ink : Colors.white,
                  child: Stack(
                    children: [
                      if (onAir)
                        Positioned.fill(
                          child: SignalArcs(
                            active: isPlaying && !isBusy,
                            // Marge de 20 + demi-bouton de 32.
                            rightInset: 52,
                            color: AppTheme.onAir,
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    station.name,
                                    style: AppTheme.display(18,
                                        color: onAir
                                            ? Colors.white
                                            : AppTheme.ink),
                                  ),
                                  const SizedBox(height: 6),
                                  _StatusLine(
                                    city: station.category,
                                    color: secondary,
                                    isBusy: isBusy,
                                    isPlaying: isPlaying,
                                    hasError: isCurrent && audio.hasError,
                                  ),
                                  if (station.description.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      station.description,
                                      style:
                                          AppTheme.body(14, color: secondary),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            PlayButton(
                              size: 64,
                              isPlaying: isPlaying,
                              isBusy: isBusy,
                              onPressed: toggle,
                              background:
                                  onAir ? Colors.white : AppTheme.primaryColor,
                              foreground:
                                  onAir ? AppTheme.primaryColor : Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusLine extends StatelessWidget {
  final String city;
  final Color color;
  final bool isBusy;
  final bool isPlaying;
  final bool hasError;

  const _StatusLine({
    required this.city,
    required this.color,
    required this.isBusy,
    required this.isPlaying,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    final String label;
    final Widget mark;
    if (hasError) {
      label = 'Station injoignable. Touchez pour réessayer.';
      mark = Icon(Icons.error_outline_rounded, size: 16, color: color);
    } else if (isBusy) {
      label = 'Connexion à la station…';
      mark = Icon(Icons.wifi_tethering_rounded, size: 16, color: color);
    } else if (isPlaying) {
      return LiveBadge(city: city, fontSize: 14);
    } else {
      if (city.isEmpty) return const SizedBox.shrink();
      label = city;
      mark = Icon(Icons.place_outlined, size: 16, color: color);
    }
    return Row(
      children: [
        mark,
        const SizedBox(width: 6),
        Expanded(
          child: Text(label, style: AppTheme.body(14, color: color, weight: 600)),
        ),
      ],
    );
  }
}

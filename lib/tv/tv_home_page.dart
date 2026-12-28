import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/podcast.dart';
import '../models/station.dart';
import '../services/audio_service.dart';
import '../services/podcast_service.dart';
import '../services/station_playback.dart';
import '../services/station_service.dart';
import '../theme/app_theme.dart';
import '../widgets/live_badge.dart';
import '../widgets/play_button.dart' show LogoFallback;
import '../widgets/station_slides.dart';
import 'tv_focusable.dart';
import 'tv_now_playing.dart';

/// Accueil pour téléviseur : l'antenne à gauche, les contenus à droite.
class TvHomePage extends StatefulWidget {
  const TvHomePage({super.key});

  @override
  State<TvHomePage> createState() => _TvHomePageState();
}

class _TvHomePageState extends State<TvHomePage> {
  static const _tabs = ['Radio', 'Podcasts', 'À propos'];
  int _tab = 0;

  late final Stream<List<RadioStation>> _stationsStream;
  late final Stream<List<Podcast>> _podcastsStream;
  List<RadioStation>? _initialStations;

  @override
  void initState() {
    super.initState();
    final stationService = context.read<StationService>();
    if (stationService.stations.isNotEmpty) {
      _initialStations = stationService.stations;
    }
    _stationsStream = stationService.getAllStations();
    _podcastsStream = context.read<PodcastService>().getPodcasts();
  }

  // Touches multimédias de la télécommande.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final audio = context.read<AudioService>();
    if (audio.currentUrl == null) return KeyEventResult.ignored;
    final isPodcast = audio.currentType == AudioType.podcast;
    final stations = context.read<StationService>().stations;
    final key = event.logicalKey;

    final VoidCallback action;
    if (key == LogicalKeyboardKey.mediaPlayPause) {
      action = audio.toggle;
    } else if (key == LogicalKeyboardKey.mediaPlay) {
      action = () {
        if (!audio.isPlaying && !audio.isLoading) audio.resume();
      };
    } else if (key == LogicalKeyboardKey.mediaPause) {
      action = audio.pause;
    } else if (key == LogicalKeyboardKey.mediaStop) {
      action = audio.stop;
    } else if (key == LogicalKeyboardKey.channelUp ||
        key == LogicalKeyboardKey.mediaTrackNext) {
      action = () => audio.playAdjacentStation(stations, 1);
    } else if (key == LogicalKeyboardKey.channelDown ||
        key == LogicalKeyboardKey.mediaTrackPrevious) {
      action = () => audio.playAdjacentStation(stations, -1);
    } else if (isPodcast && key == LogicalKeyboardKey.mediaFastForward) {
      action = () => audio.seekBy(const Duration(seconds: 30));
    } else if (isPodcast && key == LogicalKeyboardKey.mediaRewind) {
      action = () => audio.seekBy(const Duration(seconds: -10));
    } else {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) action();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Retour : d'abord l'onglet Radio, puis l'accueil de la télé.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = 0);
      },
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: Scaffold(
          backgroundColor: AppTheme.ink,
          body: Row(
            children: [
              const Expanded(flex: 9, child: TvNowPlaying()),
              Expanded(
                flex: 11,
                child: ColoredBox(
                  color: const Color(0xFF371A49),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 28, 48, 12),
                        child: Row(
                          children: [
                            for (var i = 0; i < _tabs.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: _TabButton(
                                  label: _tabs[i],
                                  selected: i == _tab,
                                  onPressed: () => setState(() => _tab = i),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: IndexedStack(
                          index: _tab,
                          children: [
                            for (final (i, view) in [
                              _buildStations(),
                              _buildPodcasts(),
                              const _TvAbout(),
                            ].indexed)
                              // Un onglet caché ne doit pas capter le focus.
                              ExcludeFocus(excluding: i != _tab, child: view),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _listPadding = EdgeInsets.fromLTRB(28, 8, 48, 32);

  Widget _buildStations() {
    return StreamBuilder<List<RadioStation>>(
      stream: _stationsStream,
      initialData: _initialStations,
      builder: (context, snapshot) {
        final stations = snapshot.data ?? const <RadioStation>[];
        if (stations.isEmpty) {
          return _Message(snapshot.hasError
              ? 'Les stations n\'ont pas pu être chargées. Vérifiez la connexion de la télé.'
              : snapshot.hasData
                  ? 'Aucune station pour le moment.'
                  : 'Recherche des stations…');
        }
        return ListView.separated(
          padding: _listPadding,
          itemCount: stations.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) =>
              _StationRow(station: stations[i], autofocus: i == 0),
        );
      },
    );
  }

  Widget _buildPodcasts() {
    return StreamBuilder<List<Podcast>>(
      stream: _podcastsStream,
      builder: (context, snapshot) {
        final podcasts = snapshot.data ?? const <Podcast>[];
        if (podcasts.isEmpty) {
          return _Message(snapshot.hasError
              ? 'Les podcasts n\'ont pas pu être chargés. Vérifiez la connexion de la télé.'
              : snapshot.hasData
                  ? 'Aucun podcast pour le moment.'
                  : 'Chargement des podcasts…');
        }
        return ListView.separated(
          padding: _listPadding,
          itemCount: podcasts.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) => _PodcastRow(podcast: podcasts[i]),
        );
      },
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  const _TabButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      onPressed: onPressed,
      selected: selected,
      background: selected ? AppTheme.primaryColor : Colors.transparent,
      builder: (context, foreground) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        child: Text(label,
            style: AppTheme.body(17, color: foreground, weight: 700)),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  const _Message(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(36, 24, 48, 24),
        child: Text(text, style: AppTheme.body(18, color: AppTheme.lilac)),
      );
}

/// Ligne commune aux stations et aux podcasts.
class _MediaRow extends StatelessWidget {
  final Widget image;
  final double imageSize;
  final String title;
  final TextStyle Function(Color) titleStyle;
  final Widget Function(Color) detail;
  final bool active;
  final bool isPlaying;
  final bool autofocus;
  final VoidCallback onPressed;

  const _MediaRow({
    required this.image,
    required this.imageSize,
    required this.title,
    required this.titleStyle,
    required this.detail,
    required this.active,
    required this.isPlaying,
    required this.onPressed,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      autofocus: autofocus,
      selected: active,
      onPressed: onPressed,
      background: active ? AppTheme.primaryColor : Colors.white10,
      builder: (context, foreground) => Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: imageSize,
              height: imageSize,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: image,
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle(foreground)),
                  const SizedBox(height: 4),
                  detail(foreground),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 32,
              color: foreground,
            ),
          ],
        ),
      ),
    );
  }
}

class _StationRow extends StatelessWidget {
  final RadioStation station;
  final bool autofocus;

  const _StationRow({required this.station, required this.autofocus});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioService>(
      builder: (context, audio, _) {
        final active = audio.isCurrentStation(station);
        return _MediaRow(
          autofocus: autofocus,
          // Les slides défilent seuls ; la télécommande ne s'y arrête pas.
          image: ExcludeFocus(
            child: StationSlides(station: station, showDots: false),
          ),
          imageSize: 88,
          title: station.name,
          titleStyle: (color) => AppTheme.display(18, color: color),
          active: active,
          isPlaying: active && (audio.isPlaying || audio.isLoading),
          onPressed: () => active ? audio.toggle() : audio.playStation(station),
          detail: (color) => active && audio.hasError
              ? Text('Station injoignable. OK pour réessayer.',
                  style: AppTheme.body(15, color: color))
              : active && audio.isPlaying && !audio.isBusy
                  ? LiveBadge(
                      city: station.category, fontSize: 14, cityColor: color)
                  : Text(station.category,
                      style: AppTheme.body(15, color: color, weight: 600)),
        );
      },
    );
  }
}

class _PodcastRow extends StatelessWidget {
  final Podcast podcast;
  const _PodcastRow({required this.podcast});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioService>(
      builder: (context, audio, _) {
        final active = audio.currentType == AudioType.podcast &&
            audio.currentUrl == podcast.audioUrl &&
            audio.currentTitle == podcast.title;
        return _MediaRow(
          image: podcast.imageUrl.isEmpty
              ? const LogoFallback()
              : CachedNetworkImage(
                  imageUrl: podcast.imageUrl,
                  memCacheWidth: 400,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const LogoFallback(),
                ),
          imageSize: 60,
          title: podcast.title,
          titleStyle: (color) => AppTheme.body(18, color: color, weight: 700),
          active: active,
          isPlaying: active && (audio.isPlaying || audio.isLoading),
          onPressed: () async {
            if (active) return audio.toggle();
            await audio.stop();
            await audio.playPodcast(
              podcast.audioUrl,
              title: podcast.title,
              subtitle: podcast.category,
              imageUrl: podcast.imageUrl,
            );
          },
          detail: (color) => Text(
            active && audio.hasError
                ? 'Lecture impossible. OK pour réessayer.'
                : podcast.category,
            style: AppTheme.body(15, color: color),
          ),
        );
      },
    );
  }
}

/// À propos, sans liens : une télé n'a ni téléphone ni messagerie.
class _TvAbout extends StatelessWidget {
  const _TvAbout();

  static const _blocks = [
    (
      'Zava-kendreny',
      'Fitoriana Filazantsara amin’ny alalan’ny Serasera',
    ),
    (
      'Sokajin\'asa misy',
      'Radio Feon\'ny Filazantsara\n'
          'Fandraisam-peo (Hira, Tantara, Toriteny, Fanentanana)\n'
          'Famokarana Raki-kira sy Raki-tsary toriteny\n'
          'Dubbing amin\'ny fiteny Malagasy\n'
          'Fampiofanana sy Fampianarana\n'
          'Fitenim-pirenena (Anglisy, Frantsay)\n'
          'Mitahiry ireo vakoka Hira sy Tantara sy sangan\'asan\'ny Kristiana',
    ),
    (
      'Fifandraisana',
      '+261 34 02 666 64\n'
          'yves.razafiharison@gmail.com\n'
          'www.flm-rff.org\n'
          'Facebook : FLF.antsirabe',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: _TvHomePageState._listPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (title, text) in _blocks)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              // Sélectionnable pour faire défiler la page à la télécommande.
              child: TvFocusable(
                onPressed: () {},
                background: Colors.white10,
                builder: (context, foreground) => Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: AppTheme.display(17, color: foreground)),
                      const SizedBox(height: 8),
                      Text(text, style: AppTheme.body(16, color: foreground)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

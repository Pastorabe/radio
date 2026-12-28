import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/podcast.dart';
import '../services/audio_service.dart';
import '../services/podcast_service.dart';
import '../theme/app_theme.dart';
import '../widgets/floating_dock.dart';
import '../widgets/play_button.dart';
import '../widgets/screen_header.dart';

class PodcastScreen extends StatefulWidget {
  const PodcastScreen({super.key});

  @override
  State<PodcastScreen> createState() => _PodcastScreenState();
}

class _PodcastScreenState extends State<PodcastScreen> {
  late final Stream<List<Podcast>> _podcastsStream =
      context.read<PodcastService>().getPodcasts();

  Widget _message(AsyncSnapshot<List<Podcast>> snapshot) {
    if (snapshot.hasError) {
      return const ScreenMessage(
        icon: Icons.cloud_off_rounded,
        text: 'Les podcasts n\'ont pas pu être chargés. '
            'Vérifiez la connexion, puis rouvrez l\'application.',
      );
    }
    return ScreenMessage(
      icon: Icons.podcasts_rounded,
      text: snapshot.hasData
          ? 'Aucun podcast pour le moment.'
          : 'Chargement des podcasts…',
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomSpace = FloatingDock.reservedHeight(context);
    return StreamBuilder<List<Podcast>>(
      stream: _podcastsStream,
      builder: (context, snapshot) {
        final podcasts = snapshot.data ?? const <Podcast>[];
        return CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: ScreenHeader(title: 'Podcasts')),
            if (podcasts.isEmpty)
              SliverToBoxAdapter(child: _message(snapshot))
            else
              SliverList.builder(
                itemCount: podcasts.length,
                itemBuilder: (context, index) =>
                    PodcastTile(podcast: podcasts[index]),
              ),
            SliverToBoxAdapter(child: SizedBox(height: bottomSpace)),
          ],
        );
      },
    );
  }
}

class PodcastTile extends StatelessWidget {
  final Podcast podcast;

  const PodcastTile({super.key, required this.podcast});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioService>(
      builder: (context, audio, _) {
        // Plusieurs podcasts partagent parfois le même fichier audio :
        // le titre permet de ne signaler que celui qui a été choisi.
        final isCurrent = audio.currentType == AudioType.podcast &&
            audio.currentUrl == podcast.audioUrl &&
            audio.currentTitle == podcast.title;
        final showCategory = podcast.category.isNotEmpty &&
            podcast.category.toLowerCase() != podcast.title.toLowerCase();

        Future<void> toggle() async {
          if (isCurrent) return audio.toggle();
          await audio.stop();
          await audio.playPodcast(
            podcast.audioUrl,
            title: podcast.title,
            subtitle: showCategory ? podcast.category : null,
            imageUrl: podcast.imageUrl,
          );
        }

        return Material(
          color: isCurrent ? Colors.white : Colors.transparent,
          child: InkWell(
            onTap: toggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 72,
                      height: 72,
                      color: Colors.white,
                      child: podcast.imageUrl.isEmpty
                          ? const LogoFallback(icon: Icons.podcasts_rounded)
                          : CachedNetworkImage(
                              imageUrl: podcast.imageUrl,
                              memCacheWidth: 300,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => const LogoFallback(
                                  icon: Icons.podcasts_rounded),
                            ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          podcast.title,
                          style: AppTheme.body(17, weight: 700),
                        ),
                        if (isCurrent && audio.hasError)
                          Text(
                            'Lecture impossible. Touchez pour réessayer.',
                            style: AppTheme.body(14, color: AppTheme.muted),
                          )
                        else if (showCategory)
                          Text(
                            podcast.category,
                            style: AppTheme.body(14, color: AppTheme.muted),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  PlayButton(
                    size: 48,
                    isPlaying: isCurrent && audio.isPlaying,
                    isBusy: isCurrent && audio.isBusy,
                    background:
                        isCurrent ? AppTheme.primaryColor : Colors.white,
                    foreground:
                        isCurrent ? Colors.white : AppTheme.primaryColor,
                    onPressed: toggle,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

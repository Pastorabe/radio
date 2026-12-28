import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import 'full_player.dart';
import 'glass_panel.dart';
import 'live_badge.dart';
import 'marquee_text.dart';
import 'play_button.dart';

class DockItem {
  final IconData icon;
  final String label;
  const DockItem(this.icon, this.label);
}

/// Bloc flottant : lecteur au-dessus, navigation en dessous.
/// Quand [navVisible] est faux, la navigation se replie et le lecteur reste.
class FloatingDock extends StatelessWidget {
  /// Hauteur à réserver sous les listes pour que rien ne reste caché.
  static double reservedHeight(BuildContext context) {
    final hasTrack =
        context.select<AudioService, bool>((a) => a.currentUrl != null);
    return (hasTrack ? 176 : 100) + MediaQuery.viewPaddingOf(context).bottom;
  }

  final List<DockItem> items;
  final int selectedIndex;
  final bool navVisible;
  final ValueChanged<int> onSelected;
  final VoidCallback onPlayerClosed;

  const FloatingDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.navVisible,
    required this.onSelected,
    required this.onPlayerClosed,
  });

  @override
  Widget build(BuildContext context) {
    final hasTrack =
        context.select<AudioService, bool>((a) => a.currentUrl != null);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 280);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: AnimatedSlide(
        duration: duration,
        curve: Curves.easeOutCubic,
        offset: navVisible || hasTrack ? Offset.zero : const Offset(0, 2),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 560),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: GlassPanel(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSize(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: hasTrack
                      ? _MiniPlayer(onClosed: onPlayerClosed)
                      : const SizedBox(width: double.infinity),
                ),
                // Sans lecteur, le bloc entier glisse : inutile de replier.
                _Collapsible(
                  expanded: navVisible || !hasTrack,
                  duration: duration,
                  child: _NavRow(
                    items: items,
                    selectedIndex: selectedIndex,
                    onSelected: onSelected,
                    duration: duration,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Collapsible extends StatelessWidget {
  final bool expanded;
  final Duration duration;
  final Widget child;

  const _Collapsible({
    required this.expanded,
    required this.duration,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: expanded ? 1 : 0),
      duration: duration,
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, t, child) => ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: t,
          child: Opacity(
            opacity: t,
            child: ExcludeSemantics(
              excluding: !expanded,
              child: IgnorePointer(ignoring: !expanded, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final List<DockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Duration duration;

  const _NavRow({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        height: 56,
        child: Stack(
          children: [
            AnimatedAlign(
              duration: duration,
              curve: Curves.easeOutCubic,
              alignment:
                  Alignment(-1 + 2 * selectedIndex / (items.length - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / items.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(child: _buildItem(context, i)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, int i) {
    return Semantics(
      button: true,
      selected: i == selectedIndex,
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => onSelected(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(items[i].icon, size: 24, color: Colors.white),
            const SizedBox(height: 2),
            Text(
              items[i].label,
              maxLines: 1,
              // La barre a une hauteur fixe : l'agrandissement y est limité.
              textScaler:
                  MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
              style: AppTheme.body(12, weight: 600, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  final VoidCallback onClosed;
  const _MiniPlayer({required this.onClosed});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioService>(
      builder: (context, audio, _) {
        final image = audio.currentImageUrl ?? '';
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () => showFullPlayer(context),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: image.isEmpty
                          ? const LogoFallback()
                          : CachedNetworkImage(
                              imageUrl: image,
                              memCacheWidth: 200,
                              fit: BoxFit.contain,
                              errorWidget: (_, __, ___) => const LogoFallback(),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MarqueeText(
                            audio.currentTitle ?? '',
                            style: AppTheme.body(15,
                                color: Colors.white, weight: 700),
                          ),
                          const SizedBox(height: 2),
                          if (isOnAir(audio))
                            LiveBadge(city: audio.currentSubtitle ?? '')
                          else
                            Text(
                              playerStatus(audio),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.body(13, color: Colors.white),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    PlayButton(
                      size: 48,
                      isPlaying: audio.isPlaying,
                      isBusy: audio.isBusy,
                      background: Colors.white,
                      foreground: AppTheme.primaryColor,
                      onPressed: audio.toggle,
                    ),
                    IconButton(
                      tooltip: 'Fermer le lecteur',
                      color: Colors.white,
                      icon: const Icon(Icons.close_rounded, size: 22),
                      onPressed: () {
                        audio.stop();
                        onClosed();
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (audio.currentType == AudioType.podcast)
              StreamBuilder<Duration>(
                stream: audio.positionStream,
                builder: (context, snapshot) {
                  final total = audio.duration?.inMilliseconds ?? 0;
                  final position = snapshot.data?.inMilliseconds ?? 0;
                  return LinearProgressIndicator(
                    minHeight: 3,
                    value: total > 0 ? (position / total).clamp(0.0, 1.0) : 0,
                    color: Colors.white,
                    backgroundColor: Colors.white24,
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

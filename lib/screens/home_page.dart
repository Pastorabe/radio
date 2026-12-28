import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../services/audio_service.dart';
import '../widgets/exit_dialog.dart';
import '../widgets/floating_dock.dart';
import 'about_screen.dart';
import 'podcast_screen.dart';
import 'radio_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  bool _navVisible = true;

  static const _items = [
    DockItem(Icons.cell_tower_rounded, 'Radio'),
    DockItem(Icons.podcasts_rounded, 'Podcasts'),
    DockItem(Icons.info_outline_rounded, 'À propos'),
  ];

  // Descendre dans la liste cache la navigation, remonter la fait revenir.
  bool _onScroll(UserScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    // Avec un lecteur d'écran, la navigation reste toujours accessible.
    if (MediaQuery.accessibleNavigationOf(context)) return false;
    // Une liste qui tient à l'écran n'a rien à découvrir sous la barre.
    if (notification.metrics.maxScrollExtent <= 0) {
      _setNavVisible(true);
    } else if (notification.direction == ScrollDirection.reverse) {
      _setNavVisible(false);
    } else if (notification.direction == ScrollDirection.forward) {
      _setNavVisible(true);
    }
    return false;
  }

  void _setNavVisible(bool visible) {
    if (_navVisible != visible) setState(() => _navVisible = visible);
  }

  // Quitter arrête aussi le son ; la touche Accueil le laisse continuer.
  Future<void> _onBack() async {
    final audio = context.read<AudioService>();
    if (!await confirmExit(context)) return;
    await audio.stop();
    await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: NotificationListener<UserScrollNotification>(
                onNotification: _onScroll,
                child: IndexedStack(
                  index: _selectedIndex,
                  children: const [
                    RadioScreen(),
                    PodcastScreen(),
                    AboutScreen(),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: FloatingDock(
                items: _items,
                selectedIndex: _selectedIndex,
                navVisible: _navVisible,
                // Sans lecteur, rien ne resterait à l'écran pour naviguer.
                onPlayerClosed: () => _setNavVisible(true),
                onSelected: (index) => setState(() {
                  _selectedIndex = index;
                  _navVisible = true;
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

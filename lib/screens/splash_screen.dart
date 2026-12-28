import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/station_service.dart';
import '../services/podcast_service.dart';
import '../models/station.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isLoading = true;
  String _loadingText = 'Chargement des stations...';
  final double _progress = 0.0;

  // Délais maximum : l'accueil doit s'ouvrir même hors connexion.
  static const _stationsTimeout = Duration(seconds: 8);
  static const _preloadTimeout = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();
    _initializeApp();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateProgress(String message) {
    if (!mounted) return;
    setState(() {
      _loadingText = message;
    });
  }

  Future<void> _initializeApp() async {
    final stationService = Provider.of<StationService>(context, listen: false);
    final podcastService = Provider.of<PodcastService>(context, listen: false);

    // 1. Charger les stations
    var stations = <RadioStation>[];
    try {
      stations =
          await stationService.getAllStations().first.timeout(_stationsTimeout);
    } catch (e) {
      debugPrint('Stations non chargées au démarrage: $e');
    }
    if (!mounted) return;

    // 2. Précharger images et podcasts ; un échec ne bloque pas l'accueil
    _updateProgress('Préchargement du contenu...');
    await Future.wait([
      _preload('images', () => _precacheStationImages(stations)),
      _preload('podcasts', () => podcastService.getPodcasts().first),
    ]);
    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    // Attendre un peu pour montrer le chargement complet
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    Navigator.of(context).pushReplacementNamed('/home');
  }

  Future<void> _preload(String name, Future<Object?> Function() load) async {
    try {
      await load().timeout(_preloadTimeout);
    } catch (e) {
      debugPrint('Préchargement incomplet ($name): $e');
    }
  }

  Future<void> _precacheStationImages(List<RadioStation> stations) async {
    final imagesToCache = <Future<void>>[];
    
    for (final station in stations) {
      // Précharger le logo
      if (station.logo.isNotEmpty) {
        imagesToCache.add(
          precacheImage(
            CachedNetworkImageProvider(station.logo),
            context,
          ).catchError((e) => debugPrint('Erreur de préchargement du logo: $e')),
        );
      }

      // Précharger les slides
      final slides = [station.slide1, station.slide2, station.slide3]
          .where((slide) => slide.isNotEmpty)
          .toList();

      for (final slide in slides) {
        imagesToCache.add(
          precacheImage(
            CachedNetworkImageProvider(slide),
            context,
          ).catchError((e) => debugPrint('Erreur de préchargement du slide: $e')),
        );
      }
    }

    // Attendre que toutes les images soient préchargées
    await Future.wait(imagesToCache);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.mainGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo ou titre animé
              FadeTransition(
                opacity: _animation,
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/foibe.png',
                      width: 150,
                      height: 150,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Kristy no torinay!',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Indicateur de progression
              if (_isLoading) ...[
                SizedBox(
                  width: 200,
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _loadingText,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

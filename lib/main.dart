import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/station_service.dart';
import 'services/audio_service.dart';
import 'services/device_info.dart';
import 'services/podcast_service.dart';
import 'screens/splash_screen.dart';
import 'screens/home_page.dart';
import 'theme/app_theme.dart';
import 'tv/tv_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DeviceInfo.load();
  await SystemChrome.setPreferredOrientations(DeviceInfo.isTv
      ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
      : [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  // Lecture en arrière-plan, avec commandes dans la notification.
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.radio.flf.audio',
    androidNotificationChannelName: 'Lecture audio',
    androidNotificationIcon: 'drawable/ic_stat_radio',
    androidNotificationOngoing: true,
  );
  // Le contenu passe sous les barres système, comme l'impose Android 15+.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await Firebase.initializeApp();
  try {
    print('=== Initialisation de Firebase ===');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialisé avec succès');
  } catch (e) {
    if (e.toString().contains('duplicate-app')) {
      print('Firebase déjà initialisé');
    } else {
      print('Erreur lors de l\'initialisation de Firebase:');
      print(e);
    }
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthService>(
          create: (_) => AuthService(),
          lazy: false,
        ),
        ChangeNotifierProvider<StationService>(
          create: (_) => StationService(),
        ),
        ChangeNotifierProvider<AudioService>(
          create: (_) => AudioService(),
        ),
        ChangeNotifierProvider<PodcastService>(
          create: (_) => PodcastService(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FOIBE LOTERANA MOMBA NY FIFANDRAISANA',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      routes: {
        '/home': (context) =>
            DeviceInfo.isTv ? const TvHomePage() : const HomePage(),
      },
    );
  }
}

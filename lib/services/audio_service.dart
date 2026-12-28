import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

enum AudioType { radio, podcast, none }

class AudioService extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  String? _currentUrl;
  String? _currentTitle;
  String? _currentSubtitle;
  String? _currentImageUrl;
  AudioType _currentType = AudioType.none;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _isBuffering = false;
  bool _hasError = false;

  // Numéro de la dernière demande : une demande plus ancienne qui se termine
  // en retard ne doit pas modifier l'état de la nouvelle.
  int _request = 0;

  AudioService() {
    _player.playerStateStream.listen((state) {
      final completed = state.processingState == ProcessingState.completed;
      _isPlaying = state.playing && !completed;
      _isBuffering = state.processingState == ProcessingState.buffering;
      if (completed && state.playing) {
        // Fin du podcast : prêt à être réécouté depuis le début.
        unawaited(_player.pause());
        unawaited(_player.seek(Duration.zero));
      }
      notifyListeners();
    });

    _player.playbackEventStream.listen(
      (_) {},
      onError: (Object e, StackTrace st) {
        debugPrint('Erreur de lecture: $e');
        // Pendant le chargement, playAudio gère lui-même l'erreur.
        if (!_isLoading && _currentUrl != null) {
          _isPlaying = false;
          _hasError = true;
          notifyListeners();
        }
      },
    );
  }

  String? get currentUrl => _currentUrl;
  String? get currentTitle => _currentTitle;
  String? get currentSubtitle => _currentSubtitle;
  String? get currentImageUrl => _currentImageUrl;
  AudioType get currentType => _currentType;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  /// Chargement initial ou mise en mémoire tampon en cours de lecture.
  bool get isBusy => _isLoading || (_isPlaying && _isBuffering);
  Duration? get duration => _player.duration;
  Duration get position => _player.position;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  Future<void> playAudio(
    String url, {
    String? title,
    String? subtitle,
    String? imageUrl,
    required AudioType type,
  }) async {
    if (url == _currentUrl && _isPlaying) {
      await pause();
      return;
    }

    final request = ++_request;
    _currentUrl = url;
    _currentTitle =
        title ?? (type == AudioType.radio ? 'Radio en direct' : 'Podcast');
    _currentSubtitle = subtitle;
    _currentImageUrl = imageUrl;
    _currentType = type;
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      await _player.stop();
      if (request != _request) return;
      final artwork = Uri.tryParse(imageUrl ?? '');
      await _player.setAudioSource(AudioSource.uri(
        Uri.parse(url),
        // Affiché dans la notification et sur l'écran verrouillé.
        tag: MediaItem(
          id: url,
          title: _currentTitle!,
          artist: subtitle,
          artUri: (artwork?.hasScheme ?? false) ? artwork : null,
        ),
      ));
      if (request != _request) return;
      _isLoading = false;
      _startPlayer();
      notifyListeners();
    } catch (e) {
      if (request != _request) return;
      debugPrint('Erreur lors de la lecture de $url: $e');
      _isPlaying = false;
      _isLoading = false;
      _hasError = true;
      notifyListeners();
    }
  }

  // play() ne se termine qu'à la pause ou à la fin : il ne faut pas l'attendre.
  void _startPlayer() {
    unawaited(_player.play().catchError((Object e) {
      debugPrint('Erreur de lecture: $e');
    }));
  }

  Future<void> playRadio(
    String url, {
    String? title,
    String? subtitle,
    String? imageUrl,
  }) =>
      playAudio(url,
          title: title,
          subtitle: subtitle,
          imageUrl: imageUrl,
          type: AudioType.radio);

  Future<void> playPodcast(
    String url, {
    String? title,
    String? subtitle,
    String? imageUrl,
  }) =>
      playAudio(url,
          title: title,
          subtitle: subtitle,
          imageUrl: imageUrl,
          type: AudioType.podcast);

  Future<void> pause() => _player.pause();

  Future<void> resume() async {
    final url = _currentUrl;
    if (url == null) return;
    // La radio repart en direct, pas là où elle avait été mise en pause.
    if (_currentType == AudioType.radio || _hasError) {
      await playAudio(url,
          title: _currentTitle,
          subtitle: _currentSubtitle,
          imageUrl: _currentImageUrl,
          type: _currentType);
    } else {
      _startPlayer();
    }
  }

  /// Bouton principal : annule le chargement, met en pause ou reprend.
  Future<void> toggle() async {
    if (_isLoading) {
      await stop();
    } else if (_isPlaying) {
      await pause();
    } else {
      await resume();
    }
  }

  Future<void> stop() async {
    _request++;
    _currentUrl = null;
    _currentTitle = null;
    _currentSubtitle = null;
    _currentImageUrl = null;
    _currentType = AudioType.none;
    _isPlaying = false;
    _isLoading = false;
    _hasError = false;
    notifyListeners();
    await _player.stop();
  }

  /// Volume propre à l'application, de 0 à 1.
  double get volume => _player.volume;

  Future<void> changeVolume(double delta) async {
    await _player.setVolume((_player.volume + delta).clamp(0.0, 1.0));
    notifyListeners();
  }

  Future<void> seek(Duration position) async {
    if (_currentType == AudioType.podcast) {
      await _player.seek(position);
    }
  }

  /// Avance ou recule, sans dépasser le début ni la fin du podcast.
  Future<void> seekBy(Duration offset) async {
    final end = _player.duration;
    if (end == null) return;
    var target = _player.position + offset;
    if (target < Duration.zero) target = Duration.zero;
    if (target > end) target = end;
    await seek(target);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}

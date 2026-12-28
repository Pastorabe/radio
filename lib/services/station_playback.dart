import '../models/station.dart';
import 'audio_service.dart';

/// Lecture des stations, commune au mobile et à la télé.
extension StationPlayback on AudioService {
  bool isCurrentStation(RadioStation station) =>
      currentType == AudioType.radio && currentUrl == station.streamUrl;

  Future<void> playStation(RadioStation station) => playRadio(
        station.streamUrl,
        title: station.name,
        subtitle: station.category,
        imageUrl: station.logo,
      );

  /// Passe à la station suivante (1) ou précédente (-1), en boucle.
  Future<void> playAdjacentStation(List<RadioStation> stations, int step) async {
    final index = stations.indexWhere(isCurrentStation);
    if (index < 0 || stations.length < 2) return;
    await playStation(stations[(index + step) % stations.length]);
  }
}

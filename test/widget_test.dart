import 'package:flutter_test/flutter_test.dart';

import 'package:radio_rff/models/podcast.dart';
import 'package:radio_rff/services/station_service.dart';

void main() {
  Map<String, Object?> station(String name, {Object? isActive}) => {
        'name': name,
        'streamUrl': 'https://exemple.org/$name',
        if (isActive != null) 'isActive': isActive,
      };

  test('les stations sont triées par numéro', () {
    final stations = StationService.parseStations({
      'station10': station('dix'),
      'station2': station('deux'),
    });
    expect(stations.map((s) => s.name), ['deux', 'dix']);
  });

  test('une station désactivée ou incomplète est masquée', () {
    final stations = StationService.parseStations({
      'station1': station('active'),
      'station2': station('coupée', isActive: false),
      'station3': {'name': 'sans flux'},
    });
    expect(stations.map((s) => s.name), ['active']);
  });

  test('une base vide ne donne aucune station', () {
    expect(StationService.parseStations(null), isEmpty);
  });

  test('les podcasts de flm-foibe.mg passent en https', () {
    final podcast = Podcast.fromJson({
      'audioUrl': 'http://flm-foibe.mg/a.mp3',
      'imageUrl': 'http://flm-foibe.mg/a.jpg',
    });
    expect(podcast.audioUrl, 'https://flm-foibe.mg/a.mp3');
    expect(podcast.imageUrl, 'https://flm-foibe.mg/a.jpg');
  });
}

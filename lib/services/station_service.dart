import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import '../models/station.dart';

class StationService extends ChangeNotifier {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  List<RadioStation> _stations = [];
  RadioStation? _selectedStation;

  // Getters
  List<RadioStation> get stations => _stations;
  RadioStation? get selectedStation => _selectedStation;

  /// Stations en direct : tout ajout, modification ou suppression dans
  /// Firebase arrive ici sans relancer l'application.
  Stream<List<RadioStation>> getAllStations() {
    return _database.child('stations').onValue.map((event) {
      _stations = parseStations(event.snapshot.value);
      notifyListeners();
      return _stations;
    });
  }

  /// Une fiche incomplète est ignorée sans masquer les autres.
  @visibleForTesting
  static List<RadioStation> parseStations(Object? value) {
    // Firebase renvoie une liste quand les clés sont 0, 1, 2…
    final entries = switch (value) {
      final Map<Object?, Object?> map => map,
      final List<Object?> list => list.asMap(),
      _ => const <Object?, Object?>{},
    };
    final stations = <RadioStation>[];
    entries.forEach((key, data) {
      if (data is! Map) return;
      final station = RadioStation.fromJson({
        for (final field in data.entries) '${field.key}': field.value,
        'id': '$key',
      });
      if (station.isPlayable && station.isActive) stations.add(station);
    });
    // station2 avant station10.
    String sortKey(RadioStation s) => s.id
        .replaceAllMapped(RegExp(r'\d+'), (m) => m[0]!.padLeft(12, '0'));
    stations.sort((a, b) => sortKey(a).compareTo(sortKey(b)));
    return stations;
  }

  // Sélectionner une station
  void selectStation(RadioStation station) {
    _selectedStation = station;
    notifyListeners();
  }

  // Désélectionner la station actuelle
  void clearSelectedStation() {
    _selectedStation = null;
    notifyListeners();
  }

  // Récupérer une station par son ID
  Future<RadioStation?> getStationById(String stationId) async {
    final snapshot = await _database.child('stations/$stationId').get();
    if (!snapshot.exists || snapshot.value == null) return null;
    
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    data['id'] = stationId;
    return RadioStation.fromJson(data);
  }

  // Ajouter une nouvelle station
  Future<void> addStation(RadioStation station) async {
    await _database.child('stations/${station.id}').set(station.toJson());
    notifyListeners();
  }

  // Mettre à jour une station
  Future<void> updateStation(RadioStation station) async {
    await _database.child('stations/${station.id}').update(station.toJson());
    notifyListeners();
  }

  // Supprimer une station
  Future<void> deleteStation(String stationId) async {
    await _database.child('stations/$stationId').remove();
    notifyListeners();
  }
}

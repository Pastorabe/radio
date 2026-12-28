import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/station.dart';
import '../services/station_service.dart';
import '../widgets/floating_dock.dart';
import '../widgets/screen_header.dart';
import '../widgets/station_card.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  // Le flux est créé une seule fois : le recréer dans build() provoquerait
  // une boucle, car chaque réception de données notifie StationService.
  late final Stream<List<RadioStation>> _stationsStream;
  List<RadioStation>? _initialStations;

  @override
  void initState() {
    super.initState();
    final stationService = context.read<StationService>();
    if (stationService.stations.isNotEmpty) {
      _initialStations = stationService.stations;
    }
    _stationsStream = stationService.getAllStations();
  }

  @override
  Widget build(BuildContext context) {
    final bottomSpace = FloatingDock.reservedHeight(context);
    return StreamBuilder<List<RadioStation>>(
      stream: _stationsStream,
      initialData: _initialStations,
      builder: (context, snapshot) {
        final stations = snapshot.data ?? const <RadioStation>[];
        return ListView(
          padding: EdgeInsets.only(bottom: bottomSpace),
          children: [
            ScreenHeader(
              title: 'Foibe Loterana',
              subtitle: 'Momba ny Fifandraisana',
              leading: Image.asset(
                'assets/images/foibe.png',
                width: 52,
                height: 52,
                excludeFromSemantics: true,
              ),
            ),
            if (stations.isNotEmpty)
              for (final station in stations)
                Padding(
                  key: ValueKey(station.id),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: StationCard(station: station),
                )
            else if (snapshot.hasError)
              const ScreenMessage(
                icon: Icons.cloud_off_rounded,
                text: 'Les stations n\'ont pas pu être chargées. '
                    'Vérifiez la connexion, puis rouvrez l\'application.',
              )
            else if (!snapshot.hasData)
              const ScreenMessage(
                icon: Icons.wifi_tethering_rounded,
                text: 'Recherche des stations… '
                    'Elles s\'afficheront dès que la connexion sera établie.',
              )
            else
              const ScreenMessage(
                icon: Icons.cell_tower_rounded,
                text: 'Aucune station pour le moment.',
              ),
          ],
        );
      },
    );
  }
}

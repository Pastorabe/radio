import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Indique si l'application tourne sur un téléviseur.
class DeviceInfo {
  static const _channel = MethodChannel('com.radio.flf/device');

  // Pour voir l'interface TV sur un émulateur classique :
  // flutter run --dart-define=FORCE_TV=true
  static const _forceTv = bool.fromEnvironment('FORCE_TV');

  static bool isTv = false;

  static Future<void> load() async {
    if (_forceTv) {
      isTv = true;
      return;
    }
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      isTv = await _channel.invokeMethod<bool>('isTv') ?? false;
    } catch (e) {
      debugPrint('Type d\'appareil inconnu: $e');
    }
  }
}

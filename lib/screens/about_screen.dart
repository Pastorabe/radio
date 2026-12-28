import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../widgets/floating_dock.dart';
import '../widgets/signal_arcs.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email,
    );
    if (!await launchUrl(emailLaunchUri)) {
      throw Exception('Could not launch $emailLaunchUri');
    }
  }

  Future<void> _launchPhone(String phone) async {
    final Uri phoneLaunchUri = Uri(
      scheme: 'tel',
      path: phone.replaceAll(' ', ''),
    );
    if (!await launchUrl(phoneLaunchUri)) {
      throw Exception('Could not launch $phoneLaunchUri');
    }
  }

  static const _radius = 18.0;

  static const _activities = [
    (Icons.cell_tower_rounded, 'Radio Feon\'ny Filazantsara', null),
    (
      Icons.mic_none_rounded,
      'Fandraisam-peo',
      'Hira, Tantara, Toriteny, Fanentanana'
    ),
    (
      Icons.videocam_outlined,
      'Famokarana Raki-kira sy Raki-tsary toriteny',
      'Mandritra ny Isatonan\'ny Toby sy Zaikabe'
    ),
    (
      Icons.translate_rounded,
      'Dubbing',
      'Fandikana ireo rakitsary miteny vahiny ho amin\'ny fiteny Malagasy'
    ),
    (Icons.school_outlined, 'Fampiofanana sy Fampianarana', null),
    (
      Icons.record_voice_over_outlined,
      'Fitenim-pirenena',
      'Anglisy, Frantsay'
    ),
    (
      Icons.movie_creation_outlined,
      'Famokarana Raki-kira sy Raki-tsary',
      'Clip'
    ),
    (
      Icons.library_music_outlined,
      'Mitahiry ireo vakoka',
      'Hira sy Tantara sy sangan\'asan\'ny Kristiana'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, FloatingDock.reservedHeight(context)),
      children: [
        _hero(),
        _section('Sokajin\'asa misy'),
        _panel([
          for (final (icon, title, detail) in _activities)
            _row(icon, title, detail),
        ]),
        _section('Fifandraisana'),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
          child: Text(
            'Raha misy ny fiaraha-miasa tianao hatao, dia aza misalasala manatona anay.',
            style: AppTheme.body(16, color: AppTheme.muted),
          ),
        ),
        _panel([
          _row(Icons.phone_outlined, '+261 34 02 666 64', 'Appeler',
              onTap: () => _launchPhone('+261 34 02 666 64')),
          _row(Icons.mail_outline_rounded, 'yves.razafiharison@gmail.com',
              'Écrire un e-mail',
              onTap: () => _launchEmail('yves.razafiharison@gmail.com')),
          _row(Icons.language_rounded, 'www.flm-rff.org', 'Ouvrir le site',
              onTap: () => _launchUrl('https://www.flm-rff.org')),
        ]),
        _section('Araho koa ny vaovao'),
        Row(
          children: [
            Expanded(
              child: _social(Icons.facebook_rounded, 'Facebook',
                  'https://facebook.com/FLF.antsirabe'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _social(Icons.telegram_rounded, 'Telegram',
                  'https://t.me/radiorff'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 32, 4, 0),
          child: Text(
            '© ${DateTime.now().year} Radio RFF. Tous droits réservés.\nVersion 1.0.2',
            textAlign: TextAlign.center,
            style: AppTheme.body(13, color: AppTheme.muted),
          ),
        ),
      ],
    );
  }

  /// La mission, avec les ondes (fixes) qui partent du logo.
  Widget _hero() {
    return Material(
      color: AppTheme.ink,
      borderRadius: BorderRadius.circular(_radius),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(
            child: SignalArcs(
              active: false,
              origin: Alignment(-0.68, -0.6),
              color: AppTheme.lilac,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/foibe.png',
                      width: 84,
                      height: 84,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Foibe Loterana Momba ny Fifandraisana',
                        style: AppTheme.body(16,
                            color: Colors.white, weight: 600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text('Zava-kendreny',
                    style: AppTheme.body(15, color: AppTheme.lilac)),
                const SizedBox(height: 6),
                Text(
                  'Fitoriana Filazantsara amin’ny alalan’ny Serasera',
                  style: AppTheme.display(23, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 32, 4, 12),
      child: Semantics(
        header: true,
        child: Text(title, style: AppTheme.display(19)),
      ),
    );
  }

  Widget _panel(List<Widget> rows) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(_radius),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 72, color: AppTheme.mist),
            rows[i],
          ],
        ],
      ),
    );
  }

  Widget _row(IconData icon, String title, String? detail,
      {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: onTap == null ? AppTheme.mist : AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 22,
                color: onTap == null ? AppTheme.primaryColor : Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.body(16, weight: 600)),
                  if (detail != null)
                    Text(detail,
                        style: AppTheme.body(14, color: AppTheme.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _social(IconData icon, String label, String url) {
    return Material(
      color: AppTheme.primaryColor,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _launchUrl(url),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: Colors.white),
              const SizedBox(width: 10),
              Flexible(
                child: Text(label,
                    style:
                        AppTheme.body(16, color: Colors.white, weight: 600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/station.dart';
import '../theme/app_theme.dart';
import 'play_button.dart' show LogoFallback;

/// Logo de la station, puis ses slides en défilement automatique.
/// Les images identiques ne sont montrées qu'une fois.
class StationSlides extends StatefulWidget {
  final RadioStation station;
  final EdgeInsets logoPadding;
  final bool showDots;

  const StationSlides({
    super.key,
    required this.station,
    this.logoPadding = EdgeInsets.zero,
    this.showDots = true,
  });

  @override
  State<StationSlides> createState() => _StationSlidesState();
}

class _StationSlidesState extends State<StationSlides> {
  static const _pause = Duration(seconds: 5);
  // Loin du début, pour pouvoir glisser dans les deux sens.
  static const _firstPage = 6000;

  final _controller = PageController(initialPage: _firstPage);
  Timer? _timer;
  int _page = _firstPage;

  List<String> get _images => widget.station.images;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restartTimer();
  }

  @override
  void didUpdateWidget(StationSlides oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Des slides ont pu être ajoutés dans Firebase pendant l'affichage.
    if (oldWidget.station.images.length != _images.length) _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (_images.length < 2 || MediaQuery.disableAnimationsOf(context)) return;
    _timer = Timer(_pause, () {
      if (!mounted || !_controller.hasClients) return;
      _controller.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _image(String url) {
    // Le logo reste entier ; les photos remplissent le cadre.
    final isLogo = url == widget.station.logo;
    return Padding(
      padding: isLogo ? widget.logoPadding : EdgeInsets.zero,
      child: CachedNetworkImage(
        imageUrl: url,
        memCacheWidth: 1080,
        fit: isLogo ? BoxFit.contain : BoxFit.cover,
        placeholder: (_, __) => const SizedBox.shrink(),
        errorWidget: (_, __, ___) => const LogoFallback(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    if (images.isEmpty) return const LogoFallback();
    if (images.length == 1) return _image(images.first);
    final current = (_page - _firstPage) % images.length;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          onPageChanged: (page) {
            setState(() => _page = page);
            _restartTimer();
          },
          itemBuilder: (_, page) =>
              _image(images[(page - _firstPage) % images.length]),
        ),
        if (widget.showDots)
          Positioned(
            left: 0,
            right: 0,
            bottom: 10,
            child: IgnorePointer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < images.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: i == current ? 18 : 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == current
                            ? AppTheme.primaryColor
                            : AppTheme.lilac,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

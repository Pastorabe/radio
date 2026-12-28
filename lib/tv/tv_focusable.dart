import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Élément sélectionnable à la télécommande. L'élément visé devient blanc :
/// à trois mètres de l'écran, on doit toujours savoir où l'on est.
class TvFocusable extends StatefulWidget {
  final Widget Function(BuildContext context, Color foreground) builder;
  final VoidCallback? onPressed;
  final BorderRadius borderRadius;
  final Color background;
  final bool autofocus;
  final bool selected;
  final String? label;

  const TvFocusable({
    super.key,
    required this.builder,
    required this.onPressed,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.background = Colors.transparent,
    this.autofocus = false,
    this.selected = false,
    this.label,
  });

  @override
  State<TvFocusable> createState() => _TvFocusableState();
}

class _TvFocusableState extends State<TvFocusable> {
  bool _focused = false;

  void _onFocusChange(bool focused) {
    setState(() => _focused = focused);
    if (focused && Scrollable.maybeOf(context) != null) {
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: AnimatedScale(
        scale: _focused ? 1.03 : 1,
        duration: const Duration(milliseconds: 150),
        child: Material(
          color: _focused ? Colors.white : widget.background,
          borderRadius: widget.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            autofocus: widget.autofocus,
            focusColor: Colors.transparent,
            onFocusChange: _onFocusChange,
            onTap: widget.onPressed,
            child: widget.builder(
              context,
              _focused ? AppTheme.ink : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

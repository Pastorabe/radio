import 'package:flutter/material.dart';

/// Ondes émises depuis [origin], comme l'antenne du logo.
/// Animées seulement quand [active] ; fixes si les animations sont réduites.
class SignalArcs extends StatefulWidget {
  final bool active;
  final Alignment origin;

  /// Distance entre le bord droit et le centre des ondes ; remplace [origin].
  final double? rightInset;
  final Color color;

  const SignalArcs({
    super.key,
    required this.active,
    this.origin = Alignment.center,
    this.rightInset,
    this.color = Colors.white,
  });

  @override
  State<SignalArcs> createState() => _SignalArcsState();
}

class _SignalArcsState extends State<SignalArcs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  void _sync() {
    if (widget.active && !MediaQuery.disableAnimationsOf(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SignalArcs oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ArcsPainter(
              _controller, widget.origin, widget.rightInset, widget.color),
        ),
      ),
    );
  }
}

class _ArcsPainter extends CustomPainter {
  final Animation<double> phase;
  final Alignment origin;
  final double? rightInset;
  final Color color;

  _ArcsPainter(this.phase, this.origin, this.rightInset, this.color)
      : super(repaint: phase);

  static const _count = 5;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final inset = rightInset;
    final center = inset == null
        ? origin.alongSize(size)
        : Offset(size.width - inset, size.height / 2);
    final reach = size.longestSide * 0.8;
    for (var i = 0; i < _count; i++) {
      final t = (i + phase.value) / _count;
      canvas.drawCircle(
        center,
        t * reach,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color.withValues(alpha: (1 - t) * 0.5),
      );
    }
  }

  @override
  bool shouldRepaint(_ArcsPainter old) =>
      old.origin != origin ||
      old.rightInset != rightInset ||
      old.color != color;
}

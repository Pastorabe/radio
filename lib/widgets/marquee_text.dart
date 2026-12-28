import 'package:flutter/material.dart';

/// Texte sur une ligne qui défile en boucle quand il est trop long.
/// S'il tient dans la largeur, ou si les animations sont réduites, il est fixe.
class MarqueeText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;

  const MarqueeText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final fullStyle = DefaultTextStyle.of(context).style.merge(style);
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: fullStyle),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final size = painter.size;
        painter.dispose();

        if (size.width <= box.maxWidth ||
            MediaQuery.disableAnimationsOf(context)) {
          return SizedBox(
            width: box.maxWidth,
            child: Text(
              text,
              style: fullStyle,
              textAlign: textAlign,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }
        return Semantics(
          label: text,
          child: ExcludeSemantics(
            child: SizedBox(
              width: box.maxWidth,
              height: size.height,
              child: _Scroller(
                key: ValueKey((text, size.width)),
                text: text,
                style: fullStyle,
                textWidth: size.width,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Scroller extends StatefulWidget {
  final String text;
  final TextStyle style;
  final double textWidth;

  const _Scroller({
    super.key,
    required this.text,
    required this.style,
    required this.textWidth,
  });

  @override
  State<_Scroller> createState() => _ScrollerState();
}

class _ScrollerState extends State<_Scroller>
    with SingleTickerProviderStateMixin {
  static const _gap = 48.0;
  static const _pixelsPerSecond = 36.0;
  static const _pauseSeconds = 1.8; // le temps de lire le début

  late final double _distance = widget.textWidth + _gap;
  late final double _seconds = _pauseSeconds + _distance / _pixelsPerSecond;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_seconds * 1000).round()),
  )..repeat();
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(_pauseSeconds / _seconds, 1),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = Text(widget.text,
        style: widget.style, maxLines: 1, softWrap: false);
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        maxWidth: double.infinity,
        child: AnimatedBuilder(
          animation: _progress,
          builder: (context, child) => Transform.translate(
            offset: Offset(-_progress.value * _distance, 0),
            child: child,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [copy, const SizedBox(width: _gap), copy],
          ),
        ),
      ),
    );
  }
}

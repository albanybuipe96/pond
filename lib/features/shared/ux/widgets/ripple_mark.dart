import 'package:flutter/material.dart';

/// Pond's mark: three fading rings around a drop.
class RippleMark extends StatelessWidget {
  const RippleMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _RippleMarkPainter(Theme.of(context).colorScheme.primary),
    );
  }
}

class _RippleMarkPainter extends CustomPainter {
  const _RippleMarkPainter(this.color);

  final Color color;

  static const _ringScales = [1.0, 0.7, 0.44];
  static const _ringAlphas = [0.35, 0.6, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final strokeWidth = radius * 0.13;

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (var i = 0; i < _ringScales.length; i++) {
      ring.color = color.withValues(alpha: _ringAlphas[i]);
      canvas.drawCircle(center, (radius - strokeWidth / 2) * _ringScales[i], ring);
    }

    canvas.drawCircle(center, radius * 0.14, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RippleMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

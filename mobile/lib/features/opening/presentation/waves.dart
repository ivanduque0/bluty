import 'package:flutter/material.dart';

/// Filled waves around a circle: [count] of them, evenly apart in the cycle,
/// each easing in at [from], growing to the edge and fading out, so they
/// look like rings moving outwards. [progress] runs from 0 to 1 per cycle.
/// The search sends three (frame 07); "Activa el Bluetooth" one, slowly.
class WavesPainter extends CustomPainter {
  const WavesPainter({
    required this.progress,
    required this.color,
    required this.from,
    required this.count,
  });

  final double progress;
  final Color color;

  /// Where each wave starts: the radius of the circle it leaves.
  final double from;
  final int count;

  /// Each wave's opacity as it leaves [from]; it fades to nothing.
  double get opacity => 0.38;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final to = size.shortestSide / 2;
    for (var i = 0; i < count; i++) {
      final t = (progress + i / count) % 1;
      final radius = from + (to - from) * Curves.easeOut.transform(t);
      // Eases in, so a new one never pops up; then fades out as it grows.
      final fade = (t / 0.15).clamp(0.0, 1.0) * (1 - t);
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = color.withValues(alpha: opacity * fade),
      );
    }
  }

  @override
  bool shouldRepaint(WavesPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.from != from ||
      old.count != count;
}

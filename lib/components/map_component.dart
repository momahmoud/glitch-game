import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../core/game.dart';
import 'package:glitch_garden/core/constants.dart';

class MapComponent extends PositionComponent
    with HasGameReference<GlitchGarden> {
  double _scanY = 0;
  double _gridPulse = 0;
  bool _pulseUp = true;

  @override
  void update(double dt) {
    super.update(dt);
    final h = game.size.y;
    _scanY += dt * 100; // Scan speed
    if (_scanY > h) _scanY = 0;

    // Grid breathing pulse
    if (_pulseUp) {
      _gridPulse += dt * 0.2;
      if (_gridPulse >= 0.1) _pulseUp = false;
    } else {
      _gridPulse -= dt * 0.2;
      if (_gridPulse <= 0.02) _pulseUp = true;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // 1. Draw Grid (Breathing)
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: _gridPulse)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final size = game.size;

    // Draw vertical lines
    for (double x = 0; x < size.x; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.y), paint);
    }

    // Draw horizontal lines
    for (double y = 0; y < size.y; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.x, y), paint);
    }

    // 2. Draw Scanline
    final scanPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, _scanY),
        Offset(0, _scanY + 20),
        [
          Colors.cyanAccent.withValues(alpha: 0),
          Colors.cyanAccent.withValues(alpha: 0.1),
          Colors.cyanAccent.withValues(alpha: 0),
        ],
        [0.0, 0.5, 1.0],
      );
    canvas.drawRect(Rect.fromLTWH(0, _scanY, size.x, 20), scanPaint);

    // 3. Draw Path
    final pathPaint = Paint()
      ..color = pathColor.withValues(alpha: 0.3)
      ..strokeWidth = 24.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8); // Glow

    final path = Path();
    if (game.levelPath.isNotEmpty) {
      path.moveTo(game.levelPath.first.x, game.levelPath.first.y);
      for (int i = 1; i < game.levelPath.length; i++) {
        path.lineTo(game.levelPath[i].x, game.levelPath[i].y);
      }
    }

    canvas.drawPath(path, pathPaint);

    // Draw path center line
    final centerPaint = Paint()
      ..color = Colors.cyanAccent.withValues(alpha: 0.5)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, centerPaint);

    // 4. Draw Nodes (Turning Points)
    final nodePaint = Paint()
      ..color = Colors.cyanAccent
      ..style = PaintingStyle.fill;

    final nodeGlow = Paint()
      ..color = Colors.cyanAccent.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    for (final point in game.levelPath) {
      canvas.drawCircle(point.toOffset(), 6, nodeGlow);
      canvas.drawCircle(point.toOffset(), 3, nodePaint);
    }
  }
}

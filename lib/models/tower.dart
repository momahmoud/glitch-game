import 'package:flame/game.dart';

class Tower {
  final String type;
  final Vector2 position;
  final double range;
  double lastFired;

  Tower({
    required this.type,
    required this.position,
    required this.range,
    this.lastFired = 0,
    this.level = 1,
  });

  int level;
}

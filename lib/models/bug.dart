import 'package:flame/game.dart';

class Bug {
  double hp;
  double maxHp;
  double armor;
  double speed;
  double shieldRegen;
  final String type;
  Vector2 position;
  int targetPointIndex = 1;

  Bug({
    required this.hp,
    required this.speed,
    required this.type,
    required this.position,
    this.armor = 0,
    this.shieldRegen = 0,
  }) : maxHp = hp;

  /// Move the bug along the provided [path] by [speed] * [dt].
  void moveAlongPath(double dt, List<Vector2> path) {
    if (path.isEmpty || targetPointIndex >= path.length) return;

    final target = path[targetPointIndex];
    final distanceToTarget = position.distanceTo(target);
    final moveAmount = speed * dt;

    if (distanceToTarget <= moveAmount) {
      // Reached the generic point
      position = target;
      targetPointIndex++;
    } else {
      // Move towards target
      final direction = (target - position).normalized();
      position += direction * moveAmount;
    }
  }
}

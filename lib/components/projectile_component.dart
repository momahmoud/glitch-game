import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../core/game.dart';
import 'bug_component.dart';

class ProjectileComponent extends PositionComponent
    with HasGameReference<GlitchGarden> {
  final BugComponent? target;
  final String type; // 'if', 'for', 'boolean'
  final double speed = 400;
  final double damage;
  Vector2 targetPosition;
  double _time = 0;

  ProjectileComponent({
    required this.target,
    required this.type,
    required this.damage,
    super.position,
  }) : targetPosition = target!.position.clone(),
       super(size: Vector2.all(16), anchor: Anchor.center);

  @override
  void onMount() {
    super.onMount();
    game.registerProjectile(this);
  }

  @override
  void onRemove() {
    game.unregisterProjectile(this);
    super.onRemove();
  }

  @override
  void update(double dt) {
    _time += dt;
    super.update(dt);

    // Update target position if it's still alive
    if (target != null && target!.isMounted) {
      targetPosition = target!.position.clone();
    }

    final direction = (targetPosition - position).normalized();
    final dist = position.distanceTo(targetPosition);
    final moveAmount = speed * dt;

    if (dist <= moveAmount) {
      // Reached destination
      position = targetPosition;
      // If target is effectively dead/gone, we still remove projectile
      // but CollisionSystem handles the actual hit detection earlier (proximity).
      // If we are here, we probably missed or target died.
      removeFromParent();
    } else {
      position += direction * moveAmount;
    }

    // Rotate to face movement
    angle = direction.screenAngle();
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint();
    final glowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    switch (type) {
      case 'if':
        // Crystal Shard (Purple)
        paint.color = const Color(0xFF7B61FF);
        glowPaint.color = const Color(0xFF7B61FF).withValues(alpha: 0.6);

        canvas.save();
        canvas.rotate(pi / 4); // Diamond
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: 6, height: 6),
          paint,
        );
        canvas.drawCircle(Offset.zero, 5, glowPaint);
        canvas.restore();
        break;

      case 'for':
        // Energy Bolt (Red/Orange)
        paint.color = const Color(0xFFFF6B6B);
        glowPaint.color = const Color(0xFFFF6B6B).withValues(alpha: 0.6);

        // Elongated capsule
        // Since we rotate the component in update, we draw pointing UP (negative Y) or according to angle.
        // screenAngle 0 is Down.
        // Let's draw pointing UP (0,-1) -> which corresponds to angle PI.
        // Wait, screenAngle() returns angle of vector (x,y).
        // If vector is (0,1) down, angle is 0.
        // If vector is (1,0) right, angle is -PI/2.
        // If we want to draw along the direction of travel...
        // We set `angle = direction.screenAngle()`.
        // The canvas is rotated by `angle`.
        // A vector (0, 1) has angle 0. So canvas is not rotated.
        // So we should draw pointing DOWN (0, 1).

        final rect = Rect.fromCenter(center: Offset.zero, width: 4, height: 12);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(2)),
          paint,
        );
        canvas.drawCircle(Offset.zero, 6, glowPaint);
        break;

      case 'boolean':
        // Sonic Ring (Teal)
        paint.color = const Color(0xFF4ECDC4);
        paint.style = PaintingStyle.stroke;
        paint.strokeWidth = 2;
        glowPaint.color = const Color(0xFF4ECDC4).withValues(alpha: 0.6);
        glowPaint.style = PaintingStyle.fill; // Glow is filled

        canvas.drawCircle(Offset.zero, 4, glowPaint); // Core
        canvas.drawCircle(Offset.zero, 6, paint); // Ring
        break;

      case 'recursion':
        // Dynamic Lightning
        paint.color = const Color(0xFFFFD700);
        paint.style = PaintingStyle.stroke;
        paint.strokeWidth = 2;
        glowPaint.color = const Color(0xFFFFD700).withValues(alpha: 0.5);

        final path = Path();
        path.moveTo(0, 8);
        double jitter = sin(_time * 20) * 3;
        path.lineTo(-3 + jitter, 2);
        path.lineTo(3 - jitter, -2);
        path.lineTo(0, -8);
        canvas.drawPath(path, paint);
        canvas.drawCircle(Offset.zero, 4, glowPaint);
        break;

      case 'broadcast':
        // Pulsing Ring
        paint.color = const Color(0xFF00FF99);
        paint.style = PaintingStyle.fill;
        glowPaint.color = const Color(0xFF00FF99).withValues(alpha: 0.4);

        double pulse = 6 + sin(_time * 15).abs() * 4;
        canvas.drawCircle(Offset.zero, 6, paint);
        canvas.drawCircle(Offset.zero, pulse, glowPaint);
        break;

      case 'sudo':
        // Rotating Core
        paint.color = const Color(0xFF000000);
        final borderPaint = Paint()
          ..color = const Color(0xFFFF0000)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        glowPaint.color = const Color(0xFFFF0000).withValues(alpha: 0.6);

        canvas.save();
        canvas.rotate(_time * 5); // Spin
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: 10, height: 14),
          paint,
        );
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: 10, height: 14),
          borderPaint,
        );
        canvas.restore();
        canvas.drawCircle(Offset.zero, 10, glowPaint);
        break;
    }
  }
}

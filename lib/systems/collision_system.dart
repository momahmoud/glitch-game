import 'package:flame/components.dart';
import '../components/bug_component.dart';
import '../core/game.dart';

class CollisionSystem extends Component with HasGameReference<GlitchGarden> {
  @override
  void update(double dt) {
    super.update(dt);

    final projectiles = game.projectiles;

    for (final projectile in projectiles) {
      final target = projectile.target;
      if (target == null || !target.isMounted) {
        projectile.removeFromParent();
        continue;
      }

      final distSq = projectile.position.distanceToSquared(target.position);
      // Hitbox logic: Bug size 32 (r=16), Projectile sum of radii. 24^2 = 576
      if (distSq < 576) {
        projectile.removeFromParent();

        // Use collision-based damage from projectile
        double damage = projectile.damage;

        switch (projectile.type) {
          case 'recursion':
            _chainLightning(target, damage); // Pass base damage to chain
            break;
          case 'broadcast':
            _broadcastExplosion(target, damage); // Pass base damage to splash
            break;
        }

        target.applyHit(projectile.type, damage);
      }
    }
  }

  void _chainLightning(BugComponent source, double baseDamage) {
    // Chain to up to 3 nearby enemies
    int jumps = 3;
    BugComponent current = source;
    Set<BugComponent> visited = {source};

    double currentDamage = baseDamage * 0.7; // Chain damage decays

    for (int i = 0; i < jumps; i++) {
      BugComponent? next;
      double closestDist = 250 * 250; // Range 250

      for (final bug in game.bugs) {
        if (visited.contains(bug)) continue;
        final d2 = bug.position.distanceToSquared(current.position);
        if (d2 < closestDist) {
          closestDist = d2;
          next = bug;
        }
      }

      if (next != null) {
        next.applyHit('recursion', currentDamage);
        visited.add(next);
        current = next;
        currentDamage *= 0.8; // Further decay
      } else {
        break;
      }
    }
  }

  void _broadcastExplosion(BugComponent source, double baseDamage) {
    // AoE Radius 160 (Square = 25600)
    const double radiusSq = 25600;
    final splashDamage = baseDamage * 0.75; // Splash is 75% of main hit

    for (final bug in game.bugs) {
      if (bug == source) continue;
      if (bug.position.distanceToSquared(source.position) < radiusSq) {
        bug.applyHit('broadcast', splashDamage);
      }
    }
  }
}

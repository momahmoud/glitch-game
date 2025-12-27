import 'package:flame/components.dart';
import 'dart:math';
import '../models/tower.dart';
import '../components/tower_component.dart';
import '../components/bug_component.dart';
import '../components/projectile_component.dart';
import '../core/game.dart';

class TargetingSystem extends Component with HasGameReference<GlitchGarden> {
  @override
  void update(double dt) {
    super.update(dt);

    final towers = game.towers;
    final bugs = game.bugs;

    for (final tower in towers) {
      final range = tower.tower.range;
      final rangeSq = range * range;

      // 1. Validate Target
      if (tower.target != null) {
        if (!tower.target!.isMounted ||
            tower.position.distanceToSquared(tower.target!.position) >
                rangeSq) {
          tower.target = null;
        }
      }

      // 2. Find New Target (Progress-Based / "First" Targeting)
      if (tower.target == null) {
        BugComponent? firstBug;
        double maxProgress = -1.0;

        // Iterate backward or optimize? For now, cached list iteration is fast enough.
        for (final bug in bugs) {
          final dstSq = tower.position.distanceToSquared(bug.position);
          if (dstSq <= rangeSq) {
            // Calculate progress: targetPointIndex is how many points we've passed.
            // We subtract the distance to the next point to get a smooth progress value.
            final nextPoint = game.levelPath[bug.bug.targetPointIndex];
            final distToNext = bug.position.distanceTo(nextPoint);
            final progress = (bug.bug.targetPointIndex * 1000.0) - distToNext;

            if (progress > maxProgress) {
              maxProgress = progress;
              firstBug = bug;
            }
          }
        }
        tower.target = firstBug;
      }

      // 3. Handle Burst Firing (For Loop)
      if (tower.burstShotsLeft > 0) {
        tower.burstTimer += dt;
        if (tower.burstTimer >= 0.1) {
          tower.burstTimer = 0;
          tower.burstShotsLeft--;
          if (tower.target != null) {
            tower.onFire(); // Visual/Haptic feedback for burst shots
            _fireProjectile(tower, tower.target!);
          }
        }
      }

      // 4. Handle Main Firing
      tower.tower.lastFired += dt;
      double cooldown = _getCooldown(tower.tower);

      if (tower.tower.lastFired >= cooldown && tower.target != null) {
        tower.tower.lastFired = 0;
        tower.onFire(); // Visual/Haptic feedback for main shot

        if (tower.tower.type == 'for') {
          // Fire first shot and setup burst
          _fireProjectile(tower, tower.target!);
          tower.burstShotsLeft = 2; // 2 more shots
          tower.burstTimer = 0;
        } else {
          _fireProjectile(tower, tower.target!);
        }
      }
    }
  }

  void _fireProjectile(TowerComponent source, BugComponent target) {
    // scale damage by level: +20% per level
    // level 1 = 1.0x, level 2 = 1.2x, level 3 = 1.44x
    final damageMultiplier = pow(1.2, source.tower.level - 1);
    final baseDamage = _getBaseDamage(source.tower.type);

    game.add(
      ProjectileComponent(
        target: target,
        type: source.tower.type,
        damage: baseDamage * damageMultiplier,
        position: source.position.clone(),
      ),
    );
  }

  double _getBaseDamage(String type) {
    switch (type) {
      case 'if':
        return 4.0;
      case 'for':
        return 10.0;
      case 'boolean':
        return 6.0;
      case 'recursion':
        return 15.0;
      case 'broadcast':
        return 40.0;
      case 'sudo':
        return 400.0;
      default:
        return 4.0;
    }
  }

  double _getCooldown(Tower tower) {
    double baseCooldown = 1.0;
    switch (tower.type) {
      case 'if':
        baseCooldown = 0.8;
        break;
      case 'for':
        baseCooldown = 1.2;
        break;
      case 'boolean':
        baseCooldown = 0.5;
        break;
      case 'recursion':
        baseCooldown = 1.2;
        break;
      case 'broadcast':
        baseCooldown = 2.0;
        break;
      case 'sudo':
        baseCooldown = 3.0;
        break;
    }

    // speed increases by 20% per level (divide duration by 1.2)
    final speedMultiplier = pow(1.2, tower.level - 1);

    // Apply Overclock (Half cooldown = Double Speed)
    final overclockMod = game.isOverclocked ? 0.5 : 1.0;

    return (baseCooldown / speedMultiplier) * overclockMod;
  }
}

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Haptics
import 'dart:math';
import '../models/bug.dart';
import '../core/game.dart';
import '../core/audio_client.dart';

class BugComponent extends PositionComponent
    with HasGameReference<GlitchGarden> {
  final Bug bug;
  // Hardcoded path for Phase 1
  List<Vector2> get path => game.levelPath;

  double _baseSpeed = 100;
  bool _isOverloaded = false; // For the low-HP speed boost
  double _freezeTimer = 0;
  double _slowTimer = 0;

  SpriteComponent? _spriteComponent;

  BugComponent({required this.bug})
    : super(size: Vector2.all(35), anchor: Anchor.center);

  @override
  void onMount() {
    super.onMount();
    game.registerBug(this);
  }

  @override
  void onRemove() {
    game.unregisterBug(this);
    super.onRemove();
  }

  @override
  Future<void> onLoad() async {
    // Set initial position
    position = bug.position;
    _baseSpeed = bug.speed;

    // Load Sprite (Use Cache if available for performance)
    Sprite? sprite = game.getCachedSprite(bug.type);

    if (sprite == null) {
      // Fallback: Load raw without transparency/processing if cache missed
      String spriteName = 'syntax_bug.png';
      switch (bug.type) {
        case 'crash':
          spriteName = 'logic_bug.png';
          break;
        case 'void':
          spriteName = 'ghost_bug_sprite.png';
          break;
        case 'kernel_panic':
          spriteName = 'kernel_panic.png';
          break;
        case 'race_condition':
          spriteName = 'race_condition.png';
          break;
        case 'trojan':
          spriteName = 'trojan.png';
          break;
        case 'spyware':
          spriteName = 'spyware.png';
          break;
      }

      try {
        sprite = await game.loadSprite(spriteName);
      } catch (e) {
        debugPrint('Error loading bug sprite: $e');
      }
    }

    if (sprite == null) {
      // Fallback
    }

    // Dynamic Sizing based on Type
    if (bug.type == 'void') {
      size = Vector2.all(30);
    } else if (bug.type == 'kernel_panic') {
      size = Vector2.all(40);
    } else if (bug.type == 'race_condition') {
      size = Vector2.all(56); // Significantly larger
    } else if (bug.type == 'trojan') {
      size = Vector2.all(56);
    } else if (bug.type == 'spyware') {
      size = Vector2.all(40);
    }

    if (sprite != null) {
      _spriteComponent = SpriteComponent(
        sprite: sprite,
        size: size,
        anchor: Anchor.center,
        position: size / 2, // Centered in parent
      );
      add(_spriteComponent!);
    } else {
      // Fallback shape
      add(CircleComponent(radius: 16, paint: Paint()..color = Colors.red));
    }

    // Pulse animation
    add(
      ScaleEffect.by(
        Vector2.all(1.2),
        EffectController(
          duration: 0.5,
          reverseDuration: 0.5,
          infinite: true,
          curve: Curves.easeInOut,
        ),
      ),
    );
  }

  @override
  void update(double dt) {
    if (_freezeTimer > 0) {
      _freezeTimer -= dt;
      bug.speed = 0;
      _spriteComponent?.paint.color = Colors.blue.withValues(
        alpha: 0.8,
      ); // Tint blue
    } else if (_slowTimer > 0) {
      _slowTimer -= dt;
      bug.speed = _baseSpeed * 0.6;
      _spriteComponent?.paint.color = Colors.green.withValues(
        alpha: 0.8,
      ); // Tint green
    } else {
      bug.speed = _baseSpeed;
      // No tint needed for unique sprites anymore
      _spriteComponent?.paint.color = const Color(0xFFFFFFFF); // Reset
    }

    super.update(dt);

    // Apply Shield Regeneration (Complexity feature)
    if (bug.hp > 0 && bug.hp < bug.maxHp && bug.shieldRegen > 0) {
      bug.hp = (bug.hp + bug.shieldRegen * dt).clamp(0.0, bug.maxHp);
    }

    // Overload: Speed boost at low HP
    if (!_isOverloaded && bug.hp < bug.maxHp * 0.3) {
      _isOverloaded = true;
      _baseSpeed *= 1.5; // Final sprint!

      _spriteComponent?.add(
        OpacityEffect.to(
          0.5,
          EffectController(duration: 0.2, reverseDuration: 0.2, infinite: true),
        ),
      );
    }

    bug.moveAlongPath(dt, path);
    position = bug.position;

    // Rotate sprite to face movement direction
    if (bug.targetPointIndex < path.length) {
      final target = path[bug.targetPointIndex];
      final diff = target - position;
      if (diff.length2 > 0) {
        // + PI/2 because sprites usually face Up or Right.
        // Be careful with rotation.
        // Let's assume sprite faces UP.
        // screenAngle 0 is Down.
        // If moving Right (1,0), angle is -PI/2.
        // If sprite faces UP, we need to rotate it to Right.
        // UP to Right is +90 deg (+PI/2).
        // angle = diff.screenAngle() + pi;
        final angle = diff.screenAngle();
        // Adjust based on sprite orientation.
        // Assuming generated sprites might be standard?
        // Let's just set angle and see.
        this.angle = angle;
      }
    }

    if (bug.targetPointIndex >= path.length) {
      game.onBugReachedEnd?.call();
      removeFromParent();
    }

    // Check for Spyware logic
    if (bug.type == 'spyware') {
      _updateSpyware(dt);
    }
  }

  void applyHit(String type, double rawDamage) {
    // Armor Soak: Reduce damage by armor value, but always do at least 1.0 damage
    final damage = (rawDamage - bug.armor).clamp(1.0, rawDamage);
    bug.hp -= damage;

    // Void (Ghost) Ability: Data Fragmentation
    // 15% chance to spawn a minor glitch error when hit
    if (bug.type == 'void' &&
        (bug.hp > 0) &&
        (Vector2.all(0).hashCode % 100 < 15)) {
      // Using a stable-ish randomish check since we don't have Random() easily here
      // But let's just use the current time or something simple
      if (DateTime.now().millisecond % 100 < 15) {
        _spawnFragment();
      }
    }

    // Flash white on hit
    _spriteComponent?.paint.colorFilter = const ColorFilter.mode(
      Colors.white,
      BlendMode.srcIn,
    );
    Future.delayed(const Duration(milliseconds: 50), () {
      _spriteComponent?.paint.colorFilter = null;
    });

    // Floating Damage Number
    final isCrit = damage > 10; // Simple critical threshold
    final damageColor = isCrit
        ? const Color(0xFFFFD700)
        : Colors.white; // Gold vs White
    final scale = isCrit ? 1.5 : 1.0;

    game.add(
      TextComponent(
          text: '-${damage.toInt()}',
          position: position.clone() + Vector2(0, -20), // Above bug
          anchor: Anchor.center,
          textRenderer: TextPaint(
            style: TextStyle(
              color: damageColor,
              fontSize: 14 * scale,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: Colors.black,
                  blurRadius: 2,
                  offset: Offset(1, 1),
                ),
              ],
            ),
          ),
        )
        ..add(
          MoveByEffect(
            Vector2(0, -30),
            EffectController(duration: 0.6, curve: Curves.easeOut),
          ),
        )
        ..add(
          ScaleEffect.to(
            Vector2.zero(),
            EffectController(duration: 0.6, startDelay: 0.2),
            onComplete: () => removeFromParent(),
          ),
        )
        ..add(RemoveEffect(delay: 0.8)), // Safety cleanup
    );

    if (bug.hp <= 0) {
      _spawnExplosion();
      game.onBugKilled?.call(bug.type); // Award bits
      removeFromParent();
      return;
    }

    if (type == 'if') {
      _freezeTimer = 1.5;
    } else if (type == 'boolean') {
      _slowTimer = 2.0;
    }
  }

  void _spawnExplosion() {
    HapticFeedback.lightImpact();
    AudioClient().playExplosion();
    game.shakeCamera(intensity: 3, duration: 0.2); // SCREEN SHAKE!

    if (bug.type == 'trojan') {
      _spawnTrojanPayload();
    }

    // 1. Particle Explosion (Catchy!)
    game.add(
      ParticleSystemComponent(
        particle: Particle.generate(
          count: 30,
          lifespan: 0.6,
          generator: (i) => AcceleratedParticle(
            acceleration: Vector2.random() * 300 - Vector2.all(150),
            speed: Vector2.random() * 400 - Vector2.all(200),
            position: position.clone(),
            child: CircleParticle(
              radius: 4 * (1 - i / 30), // Varying sizes
              paint: Paint()
                ..color = [
                  const Color(0xFFFFCC00),
                  Colors.orangeAccent,
                  Colors.white,
                ][i % 3], // Mixed colors
            ),
          ),
        ),
      ),
    );

    // 2. Floating Text Reward
    int reward = 5;
    if (bug.type == 'crash') reward = 10;
    if (bug.type == 'void') reward = 25;

    final text = TextComponent(
      text: '+$reward',
      position: position.clone(),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFFFCC00),
          fontSize: 24, // Bigger!
          fontWeight: FontWeight.w900,
          shadows: [
            Shadow(color: Colors.black, blurRadius: 4, offset: Offset(2, 2)),
          ],
        ),
      ),
    );

    game.add(text);

    // Animate text up and shrink/remove
    text.add(
      MoveByEffect(
        Vector2(0, -50),
        EffectController(duration: 1.0, curve: Curves.easeOutBack),
      ),
    );
    text.add(
      ScaleEffect.to(
        Vector2.all(1.5), // Pop up!
        EffectController(duration: 0.2, alternate: true, curve: Curves.easeOut),
        onComplete: () {
          // Just remove after the pop animation + a small delay if we want,
          // but here we can just wait for the move effect or rely on cleanup.
          // Let's just remove it after a slight delay manually or via effect controller.
          // Actually, let's keep it simple: Remove after movement.
          // The MoveByEffect takes 1.0s. This Scale is 0.2(x2)=0.4s.
          // Simplest fix: Use a RemoveEffect or just a timer.
          Future.delayed(const Duration(milliseconds: 600), () {
            text.removeFromParent();
          });
        },
      ),
    );
  }

  void _spawnFragment() {
    final fragment = Bug(
      hp: 15,
      speed: 150,
      type: 'glitch',
      position: position.clone(),
    );
    // Move fragment forward in the target index to prevent it getting stuck
    fragment.targetPointIndex = bug.targetPointIndex;
    game.add(BugComponent(bug: fragment));
  }

  // Spyware Logic
  double _stealTimer = 0;

  void _updateSpyware(double dt) {
    _stealTimer += dt;
    if (_stealTimer >= 1.0) {
      // Steal every second
      _stealTimer = 0;
      game.onBitsStolen?.call(5); // Steal 5 bits

      // Visual feedback for stealing
      final text = TextComponent(
        text: '-5',
        position: position.clone() + Vector2(0, -20),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Colors.redAccent,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      game.add(text);
      text.add(RemoveEffect(delay: 0.5));
      text.add(MoveByEffect(Vector2(0, -20), EffectController(duration: 0.5)));
    }
  }

  void _spawnTrojanPayload() {
    // Spawn 3 fast "race_condition" bugs
    for (int i = 0; i < 3; i++) {
      final offset = Vector2(cos(i * 2.0), sin(i * 2.0)) * 20;
      final payload = Bug(
        hp: 40,
        speed: 180, // Fast!
        type: 'race_condition',
        position: position.clone() + offset,
      );
      payload.targetPointIndex = bug.targetPointIndex;
      game.add(BugComponent(bug: payload));
    }
  }
}

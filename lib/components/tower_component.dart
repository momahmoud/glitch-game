import 'dart:math';
import '../core/game.dart';

import 'package:flame/components.dart';
import '../models/tower.dart';
import 'bug_component.dart';
import '../core/audio_client.dart';

import 'package:flame/events.dart';

class TowerComponent extends PositionComponent
    with HasGameReference<GlitchGarden>, TapCallbacks {
  final Tower tower;
  BugComponent? target;
  int burstShotsLeft = 0;
  double burstTimer = 0;

  SpriteComponent? _turretSprite;

  TowerComponent({required this.tower})
    : super(
        position: tower.position,
        size: Vector2.all(24),
        anchor: Anchor.center,
      );

  @override
  void onMount() {
    super.onMount();
    game.registerTower(this);
  }

  @override
  void onRemove() {
    game.unregisterTower(this);
    super.onRemove();
  }

  double _turretAngle = 0;

  // Visual: Recoil offset
  double _recoil = 0.0;

  @override
  Future<void> onLoad() async {
    // Load Sprite based on type
    final spriteName = '${tower.type}_tower.png';
    final sprite = await game.loadSprite(spriteName);

    _turretSprite = SpriteComponent(
      sprite: sprite,
      size: Vector2.all(40), // Larger than base 24 for detail
      anchor: Anchor.center,
      position: size / 2,
    );

    add(_turretSprite!);
  }

  // Method called by TargetingSystem when firing
  void onFire() {
    _recoil = 8.0; // Kick back 8 pixels
    AudioClient().playShoot();

    switch (tower.type) {
      case 'if':
        // Removed muzzle particles to clean up 'laser' look
        break;
      case 'for':
        break;
      case 'boolean':
        break;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_recoil > 0) {
      _recoil -= dt * 40; // Fast recovery
      if (_recoil < 0) _recoil = 0;
    }

    if (target != null && target!.isMounted) {
      final direction = target!.position - position;
      _turretAngle = direction.screenAngle();
    }

    // Update Sprite Rotation and Recoil
    if (_turretSprite != null) {
      // Rotate: Add PI to face correct direction (Sprite is UP)
      _turretSprite!.angle = _turretAngle + pi;

      final dir = Vector2(0, -1)..rotate(_turretAngle + pi); // Forward
      final recoilOffset = dir * -_recoil; // Backwards

      _turretSprite!.position = (size / 2) + recoilOffset;
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    game.onTowerSelected?.call(this);
  }
}

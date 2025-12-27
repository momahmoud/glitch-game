import 'package:flutter/services.dart'; // For Haptics

import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/camera.dart';
import 'package:flutter/material.dart';
import 'package:glitch_garden/core/audio_client.dart';
import '../components/tower_component.dart';
import '../models/tower.dart';
import '../systems/wave_spawner.dart';
import '../systems/targeting_system.dart';
import '../systems/collision_system.dart';
import '../components/projectile_component.dart';

import '../components/bug_component.dart';
import '../components/map_component.dart';

import 'package:glitch_garden/core/levels.dart';
import 'package:glitch_garden/core/constants.dart';

// Helper class to identify preview components in the widget tree
class BuildPreview extends PositionComponent {}

class GlitchGarden extends FlameGame {
  final Level level;

  GlitchGarden({required this.level});

  VoidCallback? onBugReachedEnd;
  VoidCallback? onVictory;
  void Function(String type)? onBugKilled;
  void Function(int wave)? onWaveChanged;
  void Function(TowerComponent tower)? onTowerSelected;
  void Function(int amount)? onBitsStolen;

  // Performance: Cached Lists to avoid O(N) filtering every frame
  final List<BugComponent> _bugs = [];
  final List<TowerComponent> _towers = [];
  final List<ProjectileComponent> _projectiles = [];

  List<BugComponent> get bugs => _bugs;
  List<TowerComponent> get towers => _towers;
  List<ProjectileComponent> get projectiles => _projectiles;

  void registerBug(BugComponent bug) => _bugs.add(bug);
  void unregisterBug(BugComponent bug) => _bugs.remove(bug);

  void registerTower(TowerComponent tower) => _towers.add(tower);
  void unregisterTower(TowerComponent tower) => _towers.remove(tower);

  void registerProjectile(ProjectileComponent p) => _projectiles.add(p);
  void unregisterProjectile(ProjectileComponent p) => _projectiles.remove(p);

  void checkVictory() {
    if (_bugs.isEmpty) {
      // Use cached list
      AudioClient().playVictory();
      onVictory?.call();
      pauseEngine();
    }
  }

  @override
  Color backgroundColor() => const Color(0xFF1E1E2E);

  void shakeCamera({double intensity = 5, double duration = 0.2}) {
    // Simple shake effect using MoveEffect on viewfinder
    // Alternates back and forth rapidly
    camera.viewfinder.add(
      MoveEffect.by(
        Vector2(intensity, intensity),
        EffectController(duration: 0.05, alternate: true, repeatCount: 4),
      ),
    );
  }

  // --- Abilities ---
  // 1. Overclock
  bool isOverclocked = false;
  double _overclockTimer = 0;

  void activateOverclock() {
    isOverclocked = true;
    _overclockTimer = 5.0; // 5 Seconds duration

    // Visual Feedback
    shakeCamera(intensity: 2);
    // Maybe a screen tint effect via an overlay component?
    // For now, shake is good.
  }

  // 2. Garbage Collection
  void activateGarbageCollection() {
    shakeCamera(intensity: 5, duration: 0.5);
    AudioClient().playExplosion();

    // Kill all bugs with < 30% HP
    for (final bug in _bugs.toList()) {
      if (bug.bug.hp < bug.bug.maxHp * 0.3) {
        bug.applyHit('sudo', 9999); // Instakill

        // Extra visual flair for GC execute
        add(
          TextComponent(
            text: 'DEL',
            position: bug.position.clone(),
            textRenderer: TextPaint(
              style: const TextStyle(
                color: Colors.red,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          )..add(RemoveEffect(delay: 0.5)),
        );
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Ability Timers
    if (isOverclocked) {
      _overclockTimer -= dt;
      if (_overclockTimer <= 0) {
        isOverclocked = false;
      }
    }
  }

  Component? _previewComponent;

  double _distToSegment(Vector2 p, Vector2 v, Vector2 w) {
    final l2 = v.distanceToSquared(w);
    if (l2 == 0) return p.distanceTo(v);
    final t = ((p.x - v.x) * (w.x - v.x) + (p.y - v.y) * (w.y - v.y)) / l2;
    if (t < 0) return p.distanceTo(v);
    if (t > 1) return p.distanceTo(w);
    final projection = v + (w - v) * t;
    return p.distanceTo(projection);
  }

  final Map<String, Sprite> _cachedSprites = {};
  String? _currentPreviewType;

  Sprite? getCachedSprite(String key) => _cachedSprites[key];

  Future<void> _loadSprites() async {
    // 1. Load Tower Sprites
    final types = towerCosts.keys; // Load keys from constants
    for (final type in types) {
      try {
        final spriteName = '${type}_tower.png';
        _cachedSprites[type] = await loadSprite(spriteName);
      } catch (e) {
        // Silently fail
      }
    }

    // 2. Load Bug Sprites
    // Map bug 'type' to 'filename'
    final bugAssets = {
      'glitch': 'syntax_bug.png',
      'crash': 'logic_bug.png',
      'void': 'ghost_bug_sprite.png',
      'trojan': 'trojan.png',
      'spyware': 'spyware.png',
      'race_condition': 'race_condition.png',
      'kernel_panic': 'kernel_panic.png',
    };

    for (final entry in bugAssets.entries) {
      try {
        _cachedSprites[entry.key] = await loadSprite(entry.value);
      } catch (e) {
        // Silently fail
      }
    }
  }

  // --- Preview Components ---
  CircleComponent? _previewRangeBorder;
  PositionComponent?
  _previewGhost; // Changed to generic PositionComponent to hold Sprite or Circle
  CircleComponent? _previewRangeCircle;

  bool _wasPreviewValid = false;

  void showPreview(String type, Vector2 rawPosition) {
    // 0. Reset if type changed
    if (_currentPreviewType != type) {
      hidePreview();
      _currentPreviewType = type;
    }

    // 1. Snap Logic
    final double gridSize = 32.0;
    final double halfGrid = gridSize / 2;
    final snappedX = (rawPosition.x / gridSize).floor() * gridSize + halfGrid;
    final snappedY = (rawPosition.y / gridSize).floor() * gridSize + halfGrid;
    final snappedPosition = Vector2(snappedX, snappedY);

    // 2. Visual Params
    double range = (type == 'sniper') ? 200 : 100;
    final isValid = validatePlacement(snappedPosition);

    // Haptics
    if (isValid != _wasPreviewValid) {
      if (isValid) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.selectionClick();
      }
      _wasPreviewValid = isValid;
    }

    final color = isValid ? Colors.green : Colors.red;

    // 3. Create or Update
    if (_previewComponent == null || !_previewComponent!.isMounted) {
      // Create Range Pulse (Breathing)
      _previewRangeCircle = CircleComponent(
        radius: range,
        paint: Paint()
          ..color = color.withValues(alpha: 0.2)
          ..style = PaintingStyle.fill,
        anchor: Anchor.center,
      );

      // Add Pulse Effect
      _previewRangeCircle!.add(
        ScaleEffect.by(
          Vector2.all(1.05),
          EffectController(duration: 0.8, alternate: true, infinite: true),
        ),
      );

      _previewRangeBorder = CircleComponent(
        radius: range,
        paint: Paint()
          ..color = color.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
        anchor: Anchor.center,
      );

      // Ghost Tower: Sprite or Fallback Circle
      if (_cachedSprites.containsKey(type)) {
        _previewGhost = SpriteComponent(
          sprite: _cachedSprites[type],
          size: Vector2.all(48), // Match TowerComponent size
          anchor: Anchor.center,
          paint: Paint()
            ..color = (isValid ? Colors.white : Colors.red).withValues(
              alpha: 0.7,
            ), // Tint
        );
      } else {
        _previewGhost = CircleComponent(
          radius: 12,
          paint: Paint()
            ..color = (isValid ? Colors.white : Colors.red).withValues(
              alpha: 0.6,
            ),
          anchor: Anchor.center,
        );
      }

      _previewComponent =
          BuildPreview() // Use the custom class
            ..position = snappedPosition
            ..addAll([
              _previewRangeCircle!,
              _previewRangeBorder!,
              _previewGhost!,
            ]);
      add(_previewComponent!);
    } else {
      // Update existing
      (_previewComponent as PositionComponent).position = snappedPosition;

      // Update colors
      _previewRangeCircle?.paint.color = color.withValues(alpha: 0.2);
      _previewRangeBorder?.paint.color = color.withValues(alpha: 0.5);

      if (_previewGhost is SpriteComponent) {
        (_previewGhost as SpriteComponent).paint.color =
            (isValid ? Colors.white : Colors.red).withValues(alpha: 0.7);
      } else if (_previewGhost is CircleComponent) {
        (_previewGhost as CircleComponent).paint.color =
            (isValid ? Colors.white : Colors.red).withValues(alpha: 0.6);
      }

      // Update radius if type changed (rare during verify same drag, but good to have)
      _previewRangeCircle?.radius = range;
      _previewRangeBorder?.radius = range;
    }
  }

  void hidePreview() {
    // 1. Remove tracked component
    if (_previewComponent != null) {
      if (_previewComponent!.parent != null) {
        _previewComponent!.removeFromParent();
      }
      _previewComponent = null;
    }

    // 2. Nuclear Option: Scour the world for any untracked Previews (Zombies)
    // This fixes the issue where multiple green ghosts appear if checks fail.
    children.whereType<BuildPreview>().forEach((c) {
      c.removeFromParent();
    });

    _currentPreviewType = null;
  }

  // Level Path Getter
  List<Vector2> get levelPath => level.path;

  void placeTower(String type, Vector2 position) {
    // Failsafe: Ensure preview is gone when placing
    hidePreview();

    // Add tower
    final tower = Tower(
      type: type,
      position: position,
      range: 100, // Hardcoded for now
    );
    add(TowerComponent(tower: tower)..priority = 10);
    HapticFeedback.mediumImpact(); // Interactvity: Haptics
    AudioClient().playBuild();
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();

    await _loadSprites();

    // Force fixed resolution viewport
    // This ensures the camera fits the exact world size into the widget, adding black bars if needed.
    // This guarantees content visibility.
    camera.viewport = FixedResolutionViewport(resolution: Vector2(400, 750));
    camera.viewfinder.position = Vector2(0, 0);
    camera.viewfinder.anchor = Anchor.topLeft;

    add(MapComponent()); // Add Map
    // Pass configured waves to spawner
    add(WaveSpawner(waves: level.waves));
    add(TargetingSystem());
    add(CollisionSystem());
  }

  // Check if position is valid for placement (not on path, not on other tower)
  bool validatePlacement(Vector2 position) {
    // 0. Check HUD Collision - REMOVED/REDUCED
    // Since we added padding to the GameWidget in main.dart, (0,0) is now safe below the HUD.
    // We can just check bounds if we want, but basically y > 0 is fine.
    if (position.y < 0) return false;

    // Check global bounds (optional, but good)
    // if (position.y > 932) return false; // Bottom bound of logical size

    // 1. Check Path Collision
    const double pathThreshold = 32.0; // Avoid path by 1 grid cell
    for (int i = 0; i < level.path.length - 1; i++) {
      final p1 = level.path[i];
      final p2 = level.path[i + 1];

      // Distance from point to segment
      final dist = _distToSegment(position, p1, p2);
      if (dist < pathThreshold) return false;
    }

    // 2. Check Existing Towers
    for (final child in children) {
      if (child is TowerComponent) {
        if (child.position.distanceTo(position) < 24) return false; // Overlap
      }
    }

    return true;
  }
}

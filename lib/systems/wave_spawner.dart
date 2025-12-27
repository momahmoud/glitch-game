import 'package:flame/components.dart';
import '../models/bug.dart';
import '../components/bug_component.dart';
import '../core/game.dart';

class WaveSpawner extends Component with HasGameReference<GlitchGarden> {
  final List<Map<String, dynamic>> waves;

  WaveSpawner({required this.waves});

  int currentWaveIndex = 0;
  double waveTimer = 0;

  List<String> spawnQueue = [];
  double spawnTimer = 0;
  final double spawnInterval = 0.6; // High intensity!

  @override
  void update(double dt) {
    super.update(dt);

    // Process Spawn Queue
    if (spawnQueue.isNotEmpty) {
      spawnTimer -= dt;
      if (spawnTimer <= 0) {
        spawnTimer = spawnInterval;
        final type = spawnQueue.removeAt(0);
        spawnBug(type);
      }
      // If we are spawning, we might pause wave timer?
      // Usually delay is "time between waves".
      // I'll pause waveTimer while spawning.
      return;
    }

    // Check for next wave
    if (currentWaveIndex < waves.length) {
      waveTimer += dt;
      final wave = waves[currentWaveIndex];
      final delay = (wave['delay'] as num).toDouble();

      if (waveTimer >= delay) {
        waveTimer = 0; // Reset for next wave
        game.onWaveChanged?.call(currentWaveIndex + 1);
        _loadWave(wave);
        currentWaveIndex++;
      }
    } else if (spawnQueue.isEmpty) {
      game.checkVictory();
    }
  }

  void _loadWave(Map<String, dynamic> wave) {
    // 1. Initial Load
    List<String> tempQueue = [];
    final bugs = wave['bugs'] as List;
    for (final group in bugs) {
      final type = group['type'] as String;
      final count = group['count'] as int;
      for (int i = 0; i < count; i++) {
        tempQueue.add(type);
      }
    }

    // 2. Separate Tanks (Void, Kernel Panic) from Swarm
    final tanks = tempQueue
        .where((b) => b == 'void' || b == 'kernel_panic')
        .toList();
    final swarm = tempQueue
        .where((b) => b != 'void' && b != 'kernel_panic')
        .toList();

    // 3. Auto-Padding: Ensure enough spacers
    final minSwarm = tanks.length + 3;
    if (swarm.length < minSwarm) {
      final needed = minSwarm - swarm.length;
      for (int i = 0; i < needed; i++) {
        swarm.add('glitch');
      }
    }

    // 4. Construction (Strict Zip)
    spawnQueue.clear();

    // A. Buffer (First 3)
    for (int i = 0; i < 3; i++) {
      spawnQueue.add(swarm.removeAt(0));
    }

    // B. Zip (Tank, Swarm, Tank, Swarm...)
    while (tanks.isNotEmpty) {
      spawnQueue.add(tanks.removeAt(0));
      if (swarm.isNotEmpty) {
        spawnQueue.add(swarm.removeAt(0));
      }
    }

    // C. Remainder
    spawnQueue.addAll(swarm);
  }

  void spawnBug(String type) {
    double hp = 25; // Base Glitch
    double speed = 130;
    double armor = 0;
    double shieldRegen = 0;

    switch (type) {
      case 'crash':
        hp = 100;
        speed = 80;
        armor = 3.0;
        break;
      case 'void':
        hp = 400;
        speed = 40;
        armor = 8.0;
        shieldRegen = 5.0;
        break;
      case 'kernel_panic': // NEW BOSS
        hp = 2000;
        speed = 25;
        armor = 15.0;
        shieldRegen = 10.0;
        break;
      case 'race_condition': // NEW RUSHER
        hp = 20;
        speed = 220;
        armor = 0;
        break;
    }

    final bug = Bug(
      hp: hp,
      speed: speed,
      type: type,
      position: game.levelPath.first.clone(),
      armor: armor,
      shieldRegen: shieldRegen,
    );
    game.add(BugComponent(bug: bug));
  }
}

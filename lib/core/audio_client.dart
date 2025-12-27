import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioClient {
  static final AudioClient _instance = AudioClient._internal();
  factory AudioClient() => _instance;
  AudioClient._internal();

  final Random _rng = Random();

  bool _isMuted = false;

  void toggleMute() {
    _isMuted = !_isMuted;
  }

  final Map<String, int> _lastPlayedTimes = {};
  int _activePlayers = 0;
  static const int maxConcurrentSounds = 8; // Prevent audio "mud"
  static const int defaultCooldownMs = 50; // Minimum gap between same sound

  Future<void> _playSfx(
    String fileName, {
    double pitchVariance = 0.0,
    int? cooldown,
  }) async {
    if (_isMuted) return;

    // 1. Rate Limiting (Per sound type)
    final now = DateTime.now().millisecondsSinceEpoch;
    final lastPlayed = _lastPlayedTimes[fileName] ?? 0;
    final minGap = cooldown ?? defaultCooldownMs;

    if (now - lastPlayed < minGap) return; // Skip if too soon

    // 2. Concurrency Limiting (Total system load)
    if (_activePlayers >= maxConcurrentSounds) return;

    try {
      _lastPlayedTimes[fileName] = now;
      _activePlayers++;

      final player = AudioPlayer();

      if (pitchVariance > 0) {
        final pitch = 1.0 + (_rng.nextDouble() - 0.5) * 2 * pitchVariance;
        player.setPlaybackRate(pitch);
      }

      await player.play(
        AssetSource('audio/$fileName'),
        mode: PlayerMode.lowLatency,
      );

      // 3. Clean disposal
      player.onPlayerComplete.listen((event) {
        if (_activePlayers > 0) _activePlayers--;
        player.dispose();
      });

      // Safety: Dispose after 2 seconds anyway if completion fails
      Future.delayed(const Duration(seconds: 2), () {
        if (player.state != PlayerState.completed &&
            player.state != PlayerState.disposed) {
          if (_activePlayers > 0) _activePlayers--;
          player.dispose();
        }
      });
    } catch (e) {
      if (_activePlayers > 0) _activePlayers--;
      debugPrint('Error playing sound $fileName: $e');
    }
  }

  void playShoot() => _playSfx('shoot.wav', pitchVariance: 0.2, cooldown: 60);
  void playExplosion() =>
      _playSfx('explosion.wav', pitchVariance: 0.2, cooldown: 100);
  void playBuild() => _playSfx('build.wav');
  void playVictory() => _playSfx('victory.wav', cooldown: 1000);
  void playGameOver() => _playSfx('game_over.wav', cooldown: 1000);
}

import 'package:flame/game.dart' hide Matrix4;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_garden/core/audio_client.dart';
import 'package:glitch_garden/core/constants.dart';
import 'package:glitch_garden/core/game.dart';
import 'package:glitch_garden/core/levels.dart';
import 'package:glitch_garden/providers/game_state.dart';
import 'package:glitch_garden/ui/game_hud.dart';
import 'package:glitch_garden/ui/level_complete.dart';
import 'package:glitch_garden/ui/level_select_screen.dart';
import 'package:glitch_garden/ui/pause_menu.dart';
import 'package:glitch_garden/ui/tower_palette.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:glitch_garden/ui/transparent_image_widget.dart';
import 'package:glitch_garden/components/tower_component.dart';

class GamePage extends ConsumerStatefulWidget {
  final Level level;
  const GamePage({super.key, required this.level});

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  late GlitchGarden _game;
  final GlobalKey _gameKey = GlobalKey();

  // State Variables
  bool _isGameOver = false;
  bool _isVictory = false;
  bool _isPaused = false;
  bool _isGlitching = false; // Glitch Effect State

  @override
  void initState() {
    super.initState();
    _initializeLevel();
  }

  /// Initializes the game instance and sets up listeners and initial state.
  void _initializeLevel() {
    _game = GlitchGarden(level: widget.level);

    // Initialize Game State Providers
    // Using Future.microtask to avoid modifying providers during the build/init cycle
    Future.microtask(() {
      ref.read(bitsProvider.notifier).state = widget.level.startingBits;
      ref.read(healthProvider.notifier).state = 100;
      ref.read(waveProvider.notifier).state = 1;
      ref.read(totalWavesProvider.notifier).state = widget.level.waves.length;
    });

    // Set up Game Callbacks
    _game.onBugReachedEnd = _handleBugReachedEnd;
    _game.onVictory = _handleVictory;
    _game.onBugKilled = _handleBugKilled;
    _game.onWaveChanged = _handleWaveChanged;
    _game.onTowerSelected = _handleTowerSelected;
    _game.onBitsStolen = (amount) {
      if (!mounted) return;
      ref.read(bitsProvider.notifier).state =
          (ref.read(bitsProvider.notifier).state - amount).clamp(0, 99999);
    };
  }

  // --- Game Callbacks ---

  void _handleBugReachedEnd() {
    Future.microtask(() async {
      if (!mounted) return;

      // Trigger Glitch Effect
      setState(() => _isGlitching = true);
      _game.shakeCamera(intensity: 5, duration: 0.2); // Flame Shake
      AudioClient().playExplosion(); // Reuse explosion sound for now

      // Reset Glitch after short duration
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) setState(() => _isGlitching = false);
      });

      ref.read(healthProvider.notifier).state -= 10;
      if (ref.read(healthProvider) <= 0) {
        AudioClient().playGameOver();
        _game.pauseEngine();
        setState(() {
          _isGameOver = true;
          _isVictory = false;
        });
      }
    });
  }

  Future<void> _handleVictory() async {
    // Save progress (Unlock next level)
    final prefs = await SharedPreferences.getInstance();
    final currentUnlocked = prefs.getInt('unlocked_level') ?? 1;
    if (widget.level.id >= currentUnlocked) {
      await prefs.setInt('unlocked_level', widget.level.id + 1);
    }

    if (!_isGameOver) {
      setState(() {
        _isGameOver = true;
        _isVictory = true;
      });
    }
  }

  void _handleBugKilled(String type) {
    int reward = 5; // Default for 'glitch'
    if (type == 'crash') reward = 10;
    if (type == 'void') reward = 25;

    Future.microtask(() {
      if (!mounted) return;
      ref.read(bitsProvider.notifier).state += reward;
    });
  }

  void _handleWaveChanged(int wave) {
    Future.microtask(() {
      if (!mounted) return;
      ref.read(waveProvider.notifier).state = wave;
    });
  }

  void _handleTowerSelected(TowerComponent tower) {
    if (_isGameOver || _isPaused) return;

    final type = tower.tower.type;
    final baseCost = towerCosts[type]!;
    final currentLevel = tower.tower.level;
    final upgradeCost = (baseCost * upgradeCostMultiplier * currentLevel)
        .toInt();
    final isMaxLevel = currentLevel >= maxTowerLevel;

    _game.pauseEngine(); // PAUSE GAME

    // Helper to get display name
    String getTowerName(String type) {
      switch (type) {
        case 'if':
          return 'Fast Blaster';
        case 'for':
          return 'Blast Cannon';
        case 'boolean':
          return 'Slow Beam';
        case 'recursion':
          return 'Chain Laser';
        case 'broadcast':
          return 'Shockwave';
        case 'sudo':
          return 'Super Sniper';
        default:
          return type.toUpperCase();
      }
    }

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8), // Darker barrier
      builder: (context) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.8, end: 1.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(scale: value, child: child);
          },
          child: Consumer(
            builder: (context, ref, child) {
              final bits = ref.watch(bitsProvider);
              final canAfford = bits >= upgradeCost;

              return Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.all(20),
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // Main Glass Card
                    Container(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF1E1E2E).withValues(alpha: 0.95),
                            const Color(0xFF2D2D44).withValues(alpha: 0.95),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFF00F0FF).withValues(alpha: 0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF00F0FF,
                            ).withValues(alpha: 0.2),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header Section
                          Row(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(
                                      0xFF00F0FF,
                                    ).withValues(alpha: 0.3),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF00F0FF,
                                      ).withValues(alpha: 0.1),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(12),
                                child: TransparentImageWidget(
                                  assetPath: 'assets/images/${type}_tower.png',
                                  width: 48,
                                  height: 48,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      getTowerName(type).toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontFamily: 'Courier', // Game font
                                        fontWeight: FontWeight.w900,
                                        fontSize: 22,
                                        letterSpacing: 1.2,
                                        shadows: [
                                          Shadow(
                                            color: Color(0xFF00F0FF),
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF00F0FF,
                                        ).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'LEVEL $currentLevel',
                                        style: const TextStyle(
                                          color: Color(0xFF00F0FF),
                                          fontFamily: 'monospace',
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),

                          // Upgrade Stats Area
                          if (!isMaxLevel) ...[
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'UPGRADE PREVIEW',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildStatBadge(
                                          Icons.bolt,
                                          'FIRE RATE',
                                          '+20%',
                                        ),
                                      ),
                                      Container(
                                        width: 1,
                                        height: 40,
                                        color: Colors.white10,
                                      ),
                                      Expanded(
                                        child: _buildStatBadge(
                                          Icons.track_changes,
                                          'DAMAGE',
                                          '+10%',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                          ] else
                            Container(
                              padding: const EdgeInsets.all(24),
                              margin: const EdgeInsets.only(bottom: 24),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFFFD700,
                                ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(
                                    0xFFFFD700,
                                  ).withValues(alpha: 0.3),
                                ),
                              ),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: Color(0xFFFFD700),
                                    size: 32,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'MAX LEVEL REACHED',
                                    style: TextStyle(
                                      color: Color(0xFFFFD700),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Action Buttons
                          Row(
                            children: [
                              // Sell Button
                              Expanded(
                                flex: 2,
                                child: TextButton(
                                  onPressed: () {
                                    final sellValue = (baseCost * 0.5).toInt();
                                    ref.read(bitsProvider.notifier).state +=
                                        sellValue;
                                    tower.removeFromParent();
                                    AudioClient().playBuild();
                                    Navigator.of(context).pop();
                                  },
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 20,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      side: BorderSide(
                                        color: Colors.red.withValues(
                                          alpha: 0.3,
                                        ),
                                        width: 2,
                                      ),
                                    ),
                                    overlayColor: Colors.red.withValues(
                                      alpha: 0.1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.delete_outline,
                                        color: Colors.redAccent,
                                        size: 24,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'SELL \$${(baseCost * 0.5).toInt()}',
                                        style: const TextStyle(
                                          color: Colors.redAccent,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Upgrade Button
                              if (!isMaxLevel)
                                Expanded(
                                  flex: 3,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: canAfford
                                          ? [
                                              const BoxShadow(
                                                color: Color(0xFF55FF55),
                                                blurRadius: 15,
                                                offset: Offset(0, 4),
                                              ),
                                            ]
                                          : [],
                                    ),
                                    child: FilledButton(
                                      onPressed: canAfford
                                          ? () {
                                              ref
                                                      .read(
                                                        bitsProvider.notifier,
                                                      )
                                                      .state -=
                                                  upgradeCost;
                                              tower.tower.level++;
                                              AudioClient().playBuild();
                                              Navigator.of(context).pop();
                                            }
                                          : null,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: canAfford
                                            ? const Color(0xFF55FF55)
                                            : const Color(0xFF2A2A35),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 18,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'UPGRADE',
                                            style: TextStyle(
                                              color: canAfford
                                                  ? Colors.black
                                                  : Colors.white24,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 16,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '\$$upgradeCost',
                                            style: TextStyle(
                                              color: canAfford
                                                  ? Colors.black87
                                                  : Colors.white12,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Expanded(
                                  flex: 3,
                                  child: SizedBox(
                                    height: 70,
                                  ), // Spacer if max level
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Close Button (Absolute positioned top-right)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E2E),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    ).then((_) {
      _game.resumeEngine(); // RESUME GAME
    });
  }

  Widget _buildStatBadge(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF00F0FF), size: 24), // Cyan icon
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF55FF55), // Green Value
            fontWeight: FontWeight.bold,
            fontSize: 20,
            fontFamily: 'monospace',
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 10,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  // --- UI Interactions ---

  void _togglePause() {
    _game.pauseEngine();
    setState(() {
      _isPaused = true;
    });
  }

  void _resumeGame() {
    _game.resumeEngine();
    setState(() {
      _isPaused = false;
    });
  }

  // --- Navigation & State Management ---

  void _resetGameState() {
    ref.invalidate(bitsProvider);
    ref.invalidate(healthProvider);
    ref.invalidate(waveProvider);
    ref.invalidate(totalWavesProvider);
  }

  void _restartLevel() {
    _resetGameState();
    // Best Practice for Retry: Instant Transition (No animation)
    // This keeps the player in the "flow" without waiting for a slide effect.
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, anim1, anim2) => GamePage(level: widget.level),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  void _quitToMenu() {
    _resetGameState();
    // Best Practice for Menu: Smooth Fade Transition
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, anim1, anim2) => const LevelSelectScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _navigateToNextLevel() async {
    // Clear game over state immediately to unfreeze UI
    setState(() {
      _isGameOver = false;
    });

    _resetGameState();

    // Brief delay for smooth transition
    await Future.delayed(const Duration(milliseconds: 200));

    final nextLevelId = widget.level.id + 1;
    final nextLevel = gameLevels.firstWhere(
      (l) => l.id == nextLevelId,
      orElse: () => widget.level,
    );

    if (nextLevel.id == nextLevelId) {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => GamePage(level: nextLevel)),
      );
    } else {
      _quitToMenu();
    }
  }

  // --- Drag & Drop Logic ---
  bool _isDropping = false;

  void _handleTowerDragMove(DragTargetDetails<String> details) {
    if (_isDropping) return; // Prevent zombie previews after drop

    if (_gameKey.currentContext != null) {
      final renderBox =
          _gameKey.currentContext!.findRenderObject() as RenderBox;
      final localPosition = renderBox.globalToLocal(details.offset);

      // Convert screen/widget coordinates to world coordinates
      final worldPosition = _game.camera.globalToLocal(
        Vector2(localPosition.dx, localPosition.dy),
      );

      _game.showPreview(details.data, worldPosition);
    }
  }

  void _handleTowerDragLeave(String? data) {
    _game.hidePreview();
  }

  void _handleTowerDragAccept(DragTargetDetails<String> details) {
    _isDropping = true; // Block any further onMove events
    _game.hidePreview();
    final type = details.data;
    final int cost = towerCosts[type] ?? 0;
    final currentBits = ref.read(bitsProvider);

    if (currentBits >= cost) {
      if (_gameKey.currentContext != null) {
        final renderBox =
            _gameKey.currentContext!.findRenderObject() as RenderBox;
        final localPosition = renderBox.globalToLocal(details.offset);
        final gamePos = _game.camera.globalToLocal(
          Vector2(localPosition.dx, localPosition.dy),
        );

        // Snap to Grid (Match Preview Logic)
        final gridSize = 32.0;
        final halfGrid = gridSize / 2;
        final snappedX = (gamePos.x / gridSize).floor() * gridSize + halfGrid;
        final snappedY = (gamePos.y / gridSize).floor() * gridSize + halfGrid;
        final snappedGamePos = Vector2(snappedX, snappedY);

        if (_game.validatePlacement(snappedGamePos)) {
          ref.read(bitsProvider.notifier).state -= cost;
          _game.placeTower(type, snappedGamePos);
        } else {
          // Placement failed (visual feedback handled by red ghost)
        }
      }
    } else {
      // Not enough bits (visual feedback handled by UI/Palette ideally)
      // _showSnackBar('Not enough Bits!', Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E), // Match Game Background
      body: Stack(
        children: [
          // 1. Game Area with DragTarget
          Column(
            children: [
              const GameHUD(),
              Expanded(
                child: DragTarget<String>(
                  onWillAcceptWithDetails: (data) {
                    _isDropping = false; // logic reset on new drag entry
                    return true;
                  },
                  onMove: _handleTowerDragMove,
                  onLeave: _handleTowerDragLeave,
                  onAcceptWithDetails: _handleTowerDragAccept,
                  builder: (context, candidateData, rejectedData) {
                    // Apply Glitch Effect (Shake + Color Tint)
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 50),
                      transform: Matrix4.translationValues(
                        _isGlitching
                            ? (DateTime.now().millisecond % 10 - 5).toDouble()
                            : 0,
                        _isGlitching
                            ? (DateTime.now().millisecond % 10 - 5).toDouble()
                            : 0,
                        0,
                      ),
                      child: ColorFiltered(
                        colorFilter: _isGlitching
                            ? const ColorFilter.mode(
                                Colors.redAccent,
                                BlendMode.modulate,
                              ) // Red tint on impact
                            : const ColorFilter.mode(
                                Colors.transparent,
                                BlendMode.dst,
                              ),
                        child: Container(
                          key: _gameKey,
                          child: ClipRect(child: GameWidget(game: _game)),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // 2. HUD Overlay (Pause Button)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GameHUD(onPause: _togglePause),
          ),

          // 3. Ability Bar (Above Palette)
          Positioned(
            left: 0,
            right: 0,
            bottom: 120, // Just above palette
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildAbilityButton(
                  icon: Icons.delete_forever,
                  label: 'GC',
                  color: Colors.redAccent,
                  cooldown: 30, // seconds
                  onPressed: () => _game.activateGarbageCollection(),
                ),
                const SizedBox(width: 16),
                _buildAbilityButton(
                  icon: Icons.speed,
                  label: 'O.C.',
                  color: Colors.amberAccent,
                  cooldown: 45, // seconds
                  onPressed: () => _game.activateOverclock(),
                ),
              ],
            ),
          ),

          // 4. Tower Palette (Fixed Bottom)
          const Positioned(left: 0, right: 0, bottom: 0, child: TowerPalette()),

          // 4. Pause Menu Overlay
          if (_isPaused)
            Positioned.fill(
              child: PauseMenu(
                onResume: _resumeGame,
                onRestart: _restartLevel,
                onQuit: _quitToMenu,
              ),
            ),

          // 5. Game Over / Victory Overlay
          if (_isGameOver)
            Positioned.fill(
              child: LevelComplete(
                isVictory: _isVictory,
                onRestart: _isVictory ? _quitToMenu : _restartLevel,
                onNextLevel: _navigateToNextLevel,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAbilityButton({
    required IconData icon,
    required String label,
    required Color color,
    required int cooldown,
    required VoidCallback onPressed,
  }) {
    return _AbilityButton(
      icon: icon,
      label: label,
      color: color,
      cooldown: cooldown,
      onPressed: onPressed,
    );
  }
}

class _AbilityButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final int cooldown;
  final VoidCallback onPressed;

  const _AbilityButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.cooldown,
    required this.onPressed,
  });

  @override
  State<_AbilityButton> createState() => _AbilityButtonState();
}

class _AbilityButtonState extends State<_AbilityButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isReady = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.cooldown),
    );
    // When done, reset
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _isReady = true);
        _controller.reset();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _activate() {
    if (!_isReady) return;
    widget.onPressed();
    setState(() => _isReady = false);
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _activate,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E), // Background
          shape: BoxShape.circle,
          border: Border.all(
            color: _isReady ? widget.color : Colors.grey,
            width: 2,
          ),
          boxShadow: _isReady
              ? [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.5),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Cooldown Overlay (Circular Progress)
            if (!_isReady)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return CircularProgressIndicator(
                      value: 1.0 - _controller.value,
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white.withValues(alpha: 0.3),
                      ),
                      strokeWidth: 60, // Fill the whole circle
                    );
                  },
                ),
              ),

            // Icon
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.icon,
                  color: _isReady ? widget.color : Colors.grey,
                  size: 24,
                ),
                const SizedBox(height: 2),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: _isReady ? Colors.white : Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

class LevelComplete extends StatefulWidget {
  final bool isVictory;
  final VoidCallback onRestart;
  final VoidCallback? onNextLevel;

  const LevelComplete({
    super.key,
    required this.isVictory,
    required this.onRestart,
    this.onNextLevel,
  });

  @override
  State<LevelComplete> createState() => _LevelCompleteState();
}

class _LevelCompleteState extends State<LevelComplete>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );

    _controller.forward();

    if (widget.isVictory) {
      _confettiController.play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Overlay & Dialog
        Container(
          color: Colors.black54,
          alignment: Alignment.center,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: FadeTransition(
              opacity: _opacityAnimation,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 32,
                ),
                decoration: BoxDecoration(
                  color: const Color(
                    0xFF0F0F1a,
                  ).withValues(alpha: 0.95), // Very Dark BG
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: widget.isVictory
                        ? const Color(0xFF55FF55)
                        : const Color(0xFFFF3333),
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.isVictory
                          ? const Color(0xFF55FF55).withValues(alpha: 0.4)
                          : const Color(0xFFFF3333).withValues(alpha: 0.4),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title Text
                    Text(
                      widget.isVictory ? 'SYSTEM\nRESTORED' : 'SYSTEM\nFAILURE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Courier', // Monospace
                        color: widget.isVictory
                            ? const Color(0xFF55FF55)
                            : const Color(0xFFFF3333),
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                        letterSpacing: 4,
                        shadows: [
                          Shadow(
                            color: widget.isVictory
                                ? const Color(0xFF55FF55)
                                : const Color(0xFFFF3333),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Subtitle
                    Text(
                      widget.isVictory
                          ? "Threat Neutralized."
                          : "Sector Compromised.",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 16,
                        fontFamily: 'Courier',
                        letterSpacing: 1.5,
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Action Buttons
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 24, // Matches the SizedBox width
                      runSpacing: 16,
                      children: [
                        // MEMU / RETRY Button
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: widget.isVictory
                                ? Colors.white.withValues(alpha: 0.1)
                                : const Color(0xFFFF3333), // Red for Retry
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 20,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            shadowColor: widget.isVictory
                                ? null
                                : const Color(0xFFFF3333),
                            elevation: widget.isVictory ? 0 : 10,
                          ),
                          onPressed: widget.onRestart,
                          child: Text(
                            widget.isVictory ? "MENU" : "RETRY",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),

                        // NEXT SECTOR / MENU Button (Primary)
                        if (widget.isVictory && widget.onNextLevel != null)
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF55FF55),
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 20,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              shadowColor: const Color(0xFF55FF55),
                              elevation: 10,
                            ),
                            onPressed: widget.onNextLevel,
                            child: const Text(
                              "NEXT SECTOR",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 2. Confetti Layer (Top Center)
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: true,
            gravity: 0.1,
            numberOfParticles: 20,
            emissionFrequency: 0.05,
            colors: const [
              Color(0xFF55FF55), // Green
              Color(0xFF00FFFF), // Cyan
              Colors.white,
            ],
          ),
        ),
      ],
    );
  }
}

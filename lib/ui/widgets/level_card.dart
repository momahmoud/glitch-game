import 'package:flutter/material.dart';
import 'package:glitch_garden/core/levels.dart';
import 'package:glitch_garden/ui/widgets/grid_painter.dart';
import 'package:glitch_garden/ui/widgets/locked_stripes_painter.dart';
import 'package:glitch_garden/ui/widgets/threat_indicator.dart';

class LevelCard extends StatefulWidget {
  final Level level;
  final bool isLocked;
  final bool isActive;
  final VoidCallback? onTap;

  const LevelCard({
    super.key,
    required this.level,
    required this.isLocked,
    required this.isActive,
    this.onTap,
  });

  @override
  State<LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<LevelCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    if (widget.isActive) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant LevelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isActive && oldWidget.isActive) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF00F0FF);
    final lockedColor = const Color(0xFFEB2F5B); // Cyberpunk Red
    final isLocked = widget.isLocked;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final pulseValue = widget.isActive ? _pulseController.value : 0.0;

          return Container(
            decoration: BoxDecoration(
              // Futuristic Shape
              color: isLocked
                  ? const Color(0xFF0A0A12) // Very Dark
                  : const Color(0xFF1A1A2E), // Darker tech blue
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isLocked
                    ? lockedColor.withValues(alpha: 0.2)
                    : themeColor.withValues(alpha: 0.5 + (pulseValue * 0.5)),
                width: isLocked ? 1 : 2,
              ),
              boxShadow: isLocked
                  ? []
                  : [
                      BoxShadow(
                        color: themeColor.withValues(
                          alpha: 0.2 + (pulseValue * 0.2),
                        ),
                        blurRadius: 12,
                        spreadRadius: -2,
                        offset: const Offset(0, 0),
                      ),
                    ],
              gradient: !isLocked
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1A1A2E),
                        const Color(0xFF252540).withValues(alpha: 0.8),
                      ],
                    )
                  : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          );
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background Detail
            if (!isLocked)
              Positioned.fill(
                child: Opacity(
                  opacity: 0.3,
                  child: CustomPaint(painter: GridPainter()),
                ),
              ),

            if (isLocked)
              Positioned.fill(
                child: Opacity(
                  opacity: 0.1,
                  child: CustomPaint(painter: LockedStripesPainter()),
                ),
              ),

            // Content
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 4.0,
                vertical: 8.0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Center: Number (Hero)
                  if (!isLocked)
                    Text(
                      widget.level.id.toString().padLeft(2, '0'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'monospace',
                        height: 1.0,
                        shadows: [
                          Shadow(
                            color: themeColor.withValues(alpha: 0.8),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),

                  if (isLocked)
                    Icon(
                      Icons.lock_outline_rounded,
                      color: lockedColor.withValues(alpha: 0.5),
                      size: 28,
                    ),

                  const SizedBox(height: 4),

                  // Bottom: Title & Text
                  if (!isLocked)
                    Text(
                      widget.level.title.toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: themeColor,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),

                  if (isLocked)
                    Text(
                      "ENCRYPTED",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: lockedColor.withValues(alpha: 0.5),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),

                  if (!isLocked) const SizedBox(height: 4),

                  if (!isLocked)
                    ThreatIndicator(
                      levelId: widget.level.id,
                      isLocked: isLocked,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class ThreatIndicator extends StatelessWidget {
  final int levelId;
  final bool isLocked;
  const ThreatIndicator({
    super.key,
    required this.levelId,
    required this.isLocked,
  });

  @override
  Widget build(BuildContext context) {
    if (isLocked) return const SizedBox.shrink(); // Don't show dots on locked

    int dots = 1;
    Color color = Colors.greenAccent;
    if (levelId > 15) {
      dots = 3;
      color = const Color(0xFFFF0055); // Cyberpunk Red
    } else if (levelId > 10) {
      dots = 3;
      color = Colors.orangeAccent;
    } else if (levelId > 5) {
      dots = 2;
      color = Colors.yellowAccent;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 6, // Slightly wider (oval-ish)
          height: 4,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: index < dots ? color : Colors.white.withValues(alpha: 0.1),
            boxShadow: index < dots
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 4,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}

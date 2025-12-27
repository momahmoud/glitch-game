import 'package:flutter/material.dart';

class UIGlitchText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const UIGlitchText({super.key, required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Stack(
          children: [
            if (value > 0.8) // Occasional flicker
              Positioned(
                left: 2,
                top: 1,
                child: Text(
                  text,
                  style: style.copyWith(
                    color: Colors.redAccent.withValues(alpha: 0.3),
                  ),
                ),
              ),
            Text(text, style: style),
          ],
        );
      },
    );
  }
}

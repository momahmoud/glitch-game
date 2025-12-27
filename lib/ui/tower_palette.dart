import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_garden/core/constants.dart';
import 'package:glitch_garden/providers/game_state.dart';
import 'transparent_image_widget.dart';

class TowerPalette extends ConsumerWidget {
  const TowerPalette({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentBits = ref.watch(bitsProvider);

    return Container(
      decoration: BoxDecoration(
        color: const Color(
          0xFF1E1E2E,
        ).withValues(alpha: 0.9), // Background color
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        top: false,
        child: SizedBox(
          height: 100, // Fixed height for better scroll control
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics:
                const ClampingScrollPhysics(), // Better for horizontal lists
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: towerCosts.keys.map((type) {
                final cost = towerCosts[type]!;
                final canAfford = currentBits >= cost;

                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: canAfford
                      ? Draggable<String>(
                          data: type,
                          feedback: _buildTowerIcon(type, true, cost, true),
                          childWhenDragging: Opacity(
                            opacity: 0.5,
                            child: _buildTowerIcon(type, false, cost, true),
                          ),
                          child: _buildTowerIcon(type, false, cost, true),
                        )
                      : _buildTowerIcon(
                          type,
                          false,
                          cost,
                          false,
                        ), // Disabled, not draggable
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTowerIcon(
    String type,
    bool isFeedback,
    int? cost,
    bool canAfford,
  ) {
    Color color;
    switch (type) {
      case 'if':
        color = const Color(0xFF7B61FF);
        break;
      case 'for':
        color = const Color(0xFFFF6B6B);
        break;
      case 'boolean':
        color = const Color(0xFF4ECDC4);
        break;
      case 'recursion':
        color = const Color(0xFFFFD700);
        break;
      case 'broadcast':
        color = const Color(0xFF00FF99);
        break;
      case 'sudo':
        color = const Color(0xFFFF0000);
        break;
      default:
        color = Colors.white;
    }

    return Opacity(
      opacity: canAfford ? 1.0 : 0.4, // Dim if can't afford
      child: Container(
        // Larger hit area for easier dragging
        padding: const EdgeInsets.all(8.0),
        color: Colors.transparent,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: isFeedback ? 72 : 64,
            height: isFeedback ? 72 : 64,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: canAfford ? color : Colors.grey.withValues(alpha: 0.5),
                width: isFeedback ? 3 : 2,
              ),
              boxShadow: canAfford
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: isFeedback ? 16 : 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : [],
            ),
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // WEAPON SPRITE
                Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: TransparentImageWidget(
                    assetPath: 'assets/images/${type}_tower.png',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
                ),

                // PRICE OVERLAY (Bottom)
                if (cost != null)
                  Positioned(
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: canAfford
                            ? Colors.black54
                            : Colors.red.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '\$$cost',
                        style: TextStyle(
                          color: canAfford ? Colors.white : Colors.white70,
                          fontWeight: FontWeight.w500,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

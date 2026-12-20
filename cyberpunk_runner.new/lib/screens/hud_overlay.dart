import 'package:flutter/material.dart';
import '../game/cyberpunk_runner_game.dart';
import '../neon.dart';

// Score, distance, coins and the pause button shown during the run.
class HudOverlay extends StatelessWidget {
  final CyberpunkRunnerGame game;

  const HudOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Align(
            alignment: Alignment.topCenter,
            // Rebuilds whenever the game bumps hudNotifier (10 times per second)
            child: ValueListenableBuilder<int>(
              valueListenable: game.hudNotifier,
              builder: (context, value, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SCORE ${game.score}', style: neonStyle(neonCyan, 20)),
                        Text('${game.distance.floor()} m', style: neonStyle(Colors.white, 16)),
                      ],
                    ),
                    Text('COINS ${game.runCoins}', style: neonStyle(neonYellow, 18)),
                    GestureDetector(
                      onTap: game.pauseGame,
                      child: const Icon(Icons.pause_circle_filled, color: neonPink, size: 40),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

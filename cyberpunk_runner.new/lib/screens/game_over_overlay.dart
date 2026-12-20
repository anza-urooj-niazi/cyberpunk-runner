import 'package:flutter/material.dart';
import '../game/cyberpunk_runner_game.dart';
import '../neon.dart';
import 'neon_button.dart';

class GameOverOverlay extends StatelessWidget {
  final CyberpunkRunnerGame game;

  const GameOverOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withAlpha(200),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('GAME OVER', style: neonStyle(neonPink, 40)),
            const SizedBox(height: 20),
            Text('SCORE: ${game.score}', style: neonStyle(neonCyan, 24)),
            const SizedBox(height: 6),
            Text('DISTANCE: ${game.distance.floor()} m', style: neonStyle(Colors.white, 16)),
            const SizedBox(height: 6),
            Text('COINS: ${game.runCoins}', style: neonStyle(neonYellow, 16)),
            const SizedBox(height: 6),
            Text('HIGH SCORE: ${game.highScore}', style: neonStyle(Colors.white, 16)),
            if (game.newHighScore) ...[
              const SizedBox(height: 10),
              Text('NEW HIGH SCORE!', style: neonStyle(neonYellow, 20)),
            ],
            const SizedBox(height: 30),
            NeonButton(text: 'RETRY', color: neonCyan, onPressed: game.restart),
            const SizedBox(height: 16),
            NeonButton(
              text: 'MAIN MENU',
              color: neonPink,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

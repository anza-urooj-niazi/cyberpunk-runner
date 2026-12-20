import 'package:flutter/material.dart';
import '../game/cyberpunk_runner_game.dart';
import '../neon.dart';
import 'neon_button.dart';

class PauseOverlay extends StatelessWidget {
  final CyberpunkRunnerGame game;

  const PauseOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withAlpha(190),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('PAUSED', style: neonStyle(neonCyan, 40)),
            const SizedBox(height: 30),
            NeonButton(text: 'RESUME', color: neonCyan, onPressed: game.resumeGame),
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

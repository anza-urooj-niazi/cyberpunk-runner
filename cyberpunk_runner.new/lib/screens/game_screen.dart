import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game/cyberpunk_runner_game.dart';
import 'game_over_overlay.dart';
import 'hud_overlay.dart';
import 'pause_overlay.dart';

// Flutter screen that holds the Flame game (GameWidget) and detects swipes.
// The HUD, pause and game-over screens are Flutter widgets drawn on top (overlays).
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final CyberpunkRunnerGame game = CyberpunkRunnerGame();

  Offset dragTotal = Offset.zero; // how far the finger moved
  bool swipeDone = false; // one swipe = one action
  static const double swipeDistance = 30; // pixels needed to count as a swipe

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (details) {
          dragTotal = Offset.zero;
          swipeDone = false;
        },
        onPanUpdate: (details) {
          if (swipeDone) return;
          dragTotal += details.delta;
          if (dragTotal.distance < swipeDistance) return;
          swipeDone = true;
          // Was the swipe more horizontal or more vertical?
          if (dragTotal.dx.abs() > dragTotal.dy.abs()) {
            if (dragTotal.dx > 0) {
              game.swipeRight();
            } else {
              game.swipeLeft();
            }
          } else {
            if (dragTotal.dy < 0) {
              game.swipeUp();
            } else {
              game.swipeDown();
            }
          }
        },
        child: GameWidget<CyberpunkRunnerGame>(
          game: game,
          initialActiveOverlays: const ['hud'],
          overlayBuilderMap: {
            'hud': (context, g) => HudOverlay(game: g),
            'pause': (context, g) => PauseOverlay(game: g),
            'gameOver': (context, g) => GameOverOverlay(game: g),
          },
        ),
      ),
    );
  }
}

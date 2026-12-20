import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../neon.dart';
import 'cyberpunk_runner_game.dart';
import 'player.dart';

// Three kinds of obstacles:
//  block = tall box, you must change lane
//  low   = short barrier, you must JUMP over it
//  high  = overhead sign, you must SLIDE under it
enum ObstacleType { block, low, high }

class Obstacle extends PositionComponent {
  final CyberpunkRunnerGame game;
  final ObstacleType type;
  final int lane;
  double z = CyberpunkRunnerGame.spawnZ; // depth: far away at the start
  double baseWidth = 0; // size when z == 1 (at the player)
  double baseHeight = 0;

  Obstacle({required this.game, required this.lane, required this.type})
      : super(anchor: Anchor.bottomCenter, priority: 1) {
    final lw = game.laneW;
    switch (type) {
      case ObstacleType.block:
        baseWidth = lw * 0.8;
        baseHeight = lw * 0.9;
        break;
      case ObstacleType.low:
        baseWidth = lw * 0.85;
        baseHeight = lw * 0.3;
        break;
      case ObstacleType.high:
        baseWidth = lw * 0.9;
        baseHeight = lw * 0.9;
        break;
    }
    placeOnScreen();
  }

  // Does touching this obstacle hurt the player right now?
  bool hurts(Player player) {
    switch (type) {
      case ObstacleType.block:
        return true;
      case ObstacleType.low:
        return !player.isJumping;
      case ObstacleType.high:
        return !player.isSliding;
    }
  }

  // Convert depth z into a screen position and size (perspective).
  void placeOnScreen() {
    position = Vector2(game.screenX(lane.toDouble(), z), game.screenY(z));
    size = Vector2(baseWidth / z, baseHeight / z);
  }

  @override
  void update(double dt) {
    super.update(dt);
    z -= game.zSpeed * dt; // come closer
    placeOnScreen();
    // Once it passes the player it is drawn in front of her.
    final wanted = z < 1 ? 6 : 1;
    if (priority != wanted) priority = wanted;
    if (z < 0.4) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final s = (1 / z).clamp(0.3, 1.6); // thinner glow lines when far away
    switch (type) {
      case ObstacleType.block:
        drawNeonRect(canvas, Rect.fromLTWH(0, 0, w, h), neonPink, lineScale: s);
        final line = Paint()
          ..color = neonPink
          ..strokeWidth = 3 * s;
        canvas.drawLine(Offset(w * 0.1, h * 0.1), Offset(w * 0.9, h * 0.9), line);
        canvas.drawLine(Offset(w * 0.9, h * 0.1), Offset(w * 0.1, h * 0.9), line);
        break;
      case ObstacleType.low:
        drawNeonRect(canvas, Rect.fromLTWH(0, 0, w, h), neonCyan, lineScale: s);
        break;
      case ObstacleType.high:
        // An arch: two legs and a top bar. You slide under it.
        drawNeonRect(canvas, Rect.fromLTWH(0, h * 0.3, w * 0.12, h * 0.7), neonPurple, lineScale: s);
        drawNeonRect(canvas, Rect.fromLTWH(w * 0.88, h * 0.3, w * 0.12, h * 0.7), neonPurple, lineScale: s);
        drawNeonRect(canvas, Rect.fromLTWH(0, 0, w, h * 0.35), neonPurple, lineScale: s);
        break;
    }
  }
}

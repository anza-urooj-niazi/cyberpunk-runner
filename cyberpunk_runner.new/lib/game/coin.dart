import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../neon.dart';
import 'cyberpunk_runner_game.dart';

// A spinning neon coin that floats towards the player in its lane.
class Coin extends PositionComponent {
  final CyberpunkRunnerGame game;
  final int lane;
  double z; // depth: far away at the start
  double time = 0;

  Coin({required this.game, required this.lane, required this.z})
      : super(anchor: Anchor.center, priority: 1) {
    placeOnScreen();
  }

  void placeOnScreen() {
    final base = game.laneW * 0.3;
    size = Vector2.all(base / z);
    // Coins float a little above the road.
    position = Vector2(
      game.screenX(lane.toDouble(), z),
      game.screenY(z) - game.laneW * 0.45 / z,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    time += dt;
    z -= game.zSpeed * dt;
    placeOnScreen();
    final wanted = z < 1 ? 6 : 1;
    if (priority != wanted) priority = wanted;
    if (z < 0.4) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    // Width shrinks and grows to look like a spinning coin.
    final w = size.x * (0.4 + 0.6 * cos(time * 5).abs());
    final rect = Rect.fromCenter(
        center: Offset(size.x / 2, size.y / 2), width: w, height: size.y);
    canvas.drawOval(
      rect,
      Paint()
        ..color = neonYellow.withAlpha(150)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 / z.clamp(1.0, 6.0)),
    );
    canvas.drawOval(rect, Paint()..color = neonYellow);
    canvas.drawOval(
      rect.deflate(size.x * 0.12),
      Paint()
        ..color = const Color(0xFFB8860B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, size.x * 0.06),
    );
  }
}

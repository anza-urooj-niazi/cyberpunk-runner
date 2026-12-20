import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../neon.dart';
import 'cyberpunk_runner_game.dart';
import 'meesha_art.dart';

// Meesha, the runner, seen FROM BEHIND (like Subway Surfers).
// This class handles her LOGIC (lane, jump, slide, position).
// Her DRAWING is in meesha_art.dart.
class Player extends PositionComponent {
  final CyberpunkRunnerGame game;

  // ---- Values you can change in the viva ----
  static const double jumpDuration = 0.7; // seconds in the air
  static const double jumpHeightFactor = 0.9; // jump height (x lane width)
  static const double slideDuration = 0.7; // seconds sliding
  static const double laneChangeSpeed = 12; // higher = snappier lane change
  static const double heightFactor = 1.9; // her height (x lane width)
  static const double runAnimationSpeed = 11; // higher = legs move faster


  int lane = 1; // target lane: 0 left, 1 middle, 2 right
  double laneF = 1; // smooth lane position (e.g. 1.4 while moving)
  bool isJumping = false;
  bool isSliding = false;
  double jumpTime = 0;
  double slideTime = 0;
  double runTime = 0;
  double jumpOffset = 0; // how many pixels she is above the ground

  Player({required this.game}) : super(anchor: Anchor.bottomCenter, priority: 5);

  @override
  Future<void> onLoad() async {
    reset();
  }

  void reset() {
    lane = 1;
    laneF = 1;
    isJumping = false;
    isSliding = false;
    jumpTime = 0;
    slideTime = 0;
    jumpOffset = 0;
  }

  void moveLeft() {
    if (lane > 0) lane--;
  }

  void moveRight() {
    if (lane < 2) lane++;
  }

  void jump() {
    if (isJumping || isSliding) return;
    isJumping = true;
    jumpTime = 0;
  }

  void slide() {
    if (isJumping || isSliding) return;
    isSliding = true;
    slideTime = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    runTime += dt;

    // Glide smoothly towards the target lane.
    laneF += (lane - laneF) * min(1.0, laneChangeSpeed * dt);

    // Jump: a sine curve goes up and back down.
    jumpOffset = 0;
    if (isJumping) {
      jumpTime += dt;
      if (jumpTime >= jumpDuration) {
        isJumping = false;
      } else {
        jumpOffset = sin(jumpTime / jumpDuration * pi) * game.laneW * jumpHeightFactor;
      }
    }

    if (isSliding) {
      slideTime += dt;
      if (slideTime >= slideDuration) isSliding = false;
    }

    final h = game.laneW * heightFactor;
    size = Vector2(h * 0.6, h);
    position = Vector2(game.screenX(laneF, 1), game.groundY - jumpOffset);
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;

    // Shadow stays on the ground even when she jumps.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h + jumpOffset), width: w * 0.9, height: h * 0.07),
      Paint()..color = neonCyan.withAlpha(70),
    );

    canvas.save();
    if (isSliding) {
      // Slide = squash her down, keeping her feet on the ground.
      canvas.translate(0, h);
      canvas.scale(1.15, 0.55);
      canvas.translate(0, -h);
    }
    // The drawing itself is in meesha_art.dart
    MeeshaArt.drawBack(
      canvas,
      w,
      h,
      phase: runTime * runAnimationSpeed,
      jumping: isJumping,
      sliding: isSliding,
    );
    canvas.restore();
  }
}

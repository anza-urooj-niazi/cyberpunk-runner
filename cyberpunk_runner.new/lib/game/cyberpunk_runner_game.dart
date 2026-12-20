import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'coin.dart';
import 'obstacle.dart';
import 'player.dart';
import 'road_background.dart'; 

// The main game class. Flame calls update() and render() every frame (game loop).
//
// PERSPECTIVE IDEA (like Subway Surfers):
// Every object has a depth number "z".  z = 1 means "at the player".
// Bigger z = further away (small, near the horizon).  Smaller z = closer to camera.
// Each frame objects move closer:  z = z - zSpeed * dt
// Then we convert z into a screen position and size:
//     screenY = horizonY + (groundY - horizonY) / z
//     screenX = centerX + (lane - 1) * laneW / z
//     size    = baseSize / z
class CyberpunkRunnerGame extends FlameGame {
  // ---- Values you can change in the viva ----
  static const double startSpeed = 350; // starting speed
  static const double maxSpeed = 800; // speed never goes above this
  static const double speedIncrease = 10; // speed gained every second
  static const int coinValue = 10; // score points per coin
  static const double coinSpawnEvery = 2.2; // seconds between coin rows
  static const double spawnZ = 7; // how far away new objects appear

  final Random random = Random();

  double speed = startSpeed;
  double distance = 0; // in "meters"
  int runCoins = 0; // coins collected in this run
  int highScore = 0;
  int totalCoins = 0;
  bool isGameOver = false;
  bool isPaused = false;
  bool newHighScore = false;

  late Player player;
  double spawnTimer = 0;
  double coinTimer = 0;
  int lastObstacleLane = 1;

  // The HUD listens to this and redraws a few times per second.
  final ValueNotifier<int> hudNotifier = ValueNotifier<int>(0);
  double hudTimer = 0;

  // ---- Screen maths (works in portrait AND landscape) ----
  double get laneW => min(size.x * 0.28, size.y * 0.20); // width of one lane at the player
  double get horizonY => size.y * 0.30; // where the road ends in the distance
  double get groundY => size.y * 0.84; // where the player's feet are
  double get zSpeed => speed / 150; // how fast z shrinks (depth units per second)

  double screenY(double z) => horizonY + (groundY - horizonY) / z;
  double screenX(double lane, double z) => size.x / 2 + (lane - 1) * laneW / z;

  int get score => distance.floor() + runCoins * coinValue;

  @override
  Color backgroundColor() => const Color(0xFF050816);

  @override
  Future<void> onLoad() async {
    highScore = await StorageService.loadHighScore();
    totalCoins = await StorageService.loadCoins();

    add(RoadBackground(this));
    player = Player(game: this);
    add(player);
  }

  @override
  void update(double dt) {
    if (isGameOver) return; // freeze everything after game over
    super.update(dt); // updates all child components (player, obstacles...)

    // Difficulty: speed rises slowly until maxSpeed.
    speed = min(maxSpeed, speed + speedIncrease * dt);
    distance += speed * dt / 100;

    // Spawn obstacles. Faster speed -> shorter gap between obstacles.
    spawnTimer += dt;
    final spawnInterval = max(0.8, 1.6 * startSpeed / speed);
    if (spawnTimer >= spawnInterval) {
      spawnTimer = 0;
      spawnObstacle();
    }

    coinTimer += dt;
    if (coinTimer >= coinSpawnEvery) {
      coinTimer = 0;
      spawnCoins();
    }

    checkCollisions();

    hudTimer += dt;
    if (hudTimer >= 0.1) {
      hudTimer = 0;
      hudNotifier.value++;
    }
  }

  void spawnObstacle() {
    final lane = random.nextInt(3);
    lastObstacleLane = lane;
    final type = ObstacleType.values[random.nextInt(ObstacleType.values.length)];
    add(Obstacle(game: this, lane: lane, type: type));
  }

  void spawnCoins() {
    int lane = random.nextInt(3);
    if (lane == lastObstacleLane) lane = (lane + 1) % 3; // keep coins off the obstacle lane
    for (int i = 0; i < 4; i++) {
      add(Coin(game: this, lane: lane, z: spawnZ + i * 0.6));
    }
  }

  // An object touches the player when it is in her lane AND at her depth (z about 1).
  bool touchesPlayer(double z, int lane) {
    final sameLane = (lane - player.laneF).abs() < 0.6;
    final sameDepth = z > 0.8 && z < 1.2;
    return sameLane && sameDepth;
  }

  void checkCollisions() {
    for (final obstacle in children.whereType<Obstacle>().toList()) {
      if (touchesPlayer(obstacle.z, obstacle.lane) && obstacle.hurts(player)) {
        endGame();
        return;
      }
    }

    for (final coin in children.whereType<Coin>().toList()) {
      if (touchesPlayer(coin.z, coin.lane)) {
        runCoins++;
        coin.removeFromParent();
      }
    }
  }

  Future<void> endGame() async {
    isGameOver = true;
    newHighScore = score > highScore;
    if (newHighScore) highScore = score;
    totalCoins += runCoins;
    hudNotifier.value++;
    overlays.remove('hud');
    overlays.add('gameOver');
    await StorageService.saveHighScore(highScore);
    await StorageService.saveCoins(totalCoins);
  }

  void restart() {
    for (final o in children.whereType<Obstacle>().toList()) {
      o.removeFromParent();
    }
    for (final c in children.whereType<Coin>().toList()) {
      c.removeFromParent();
    }
    speed = startSpeed;
    distance = 0;
    runCoins = 0;
    spawnTimer = 0;
    coinTimer = 0;
    isGameOver = false;
    newHighScore = false;
    player.reset();
    overlays.remove('gameOver');
    overlays.add('hud');
  }

  void pauseGame() {
    if (isGameOver || isPaused) return;
    isPaused = true;
    pauseEngine();
    overlays.add('pause');
  }

  void resumeGame() {
    isPaused = false;
    overlays.remove('pause');
    resumeEngine();
  }

  // Called by the swipe detector in game_screen.dart
  void swipeLeft() {
    if (!isGameOver && !isPaused) player.moveLeft();
  }

  void swipeRight() {
    if (!isGameOver && !isPaused) player.moveRight();
  }

  void swipeUp() {
    if (!isGameOver && !isPaused) player.jump();
  }

  void swipeDown() {
    if (!isGameOver && !isPaused) player.slide();
  }
}

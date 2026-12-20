import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../neon.dart';
import 'cyberpunk_runner_game.dart';

// Night city in perspective: a road that narrows to the horizon,
// neon towers on both sides and a faint skyline in the distance.
// scrollZ moves forward every frame, so towers and lane lines rush towards us.
class RoadBackground extends Component {
  final CyberpunkRunnerGame game;
  static const int towersPerSide = 12; // towers on each side
  static const double spacing = 1.0; // depth gap between towers

  double scrollZ = 0;
  final List<double> towerHeights = []; // in lane widths
  final List<Color> towerColors = [];
  final List<Rect> skyline = []; // x, width, height as fractions of the screen
  final List<Color> palette = [neonCyan, neonPink, neonPurple, neonBlue];

  RoadBackground(this.game) : super(priority: -10);

  @override
  Future<void> onLoad() async {
    final random = Random();
    for (int i = 0; i < towersPerSide * 2; i++) {
      towerHeights.add(2.5 + random.nextDouble() * 3.5);
      towerColors.add(palette[random.nextInt(palette.length)]);
    }
    double x = 0;
    while (x < 1) {
      final w = 0.03 + random.nextDouble() * 0.05;
      final h = 0.05 + random.nextDouble() * 0.15;
      skyline.add(Rect.fromLTWH(x, 0, w, h));
      x += w;
    }
  }

  @override
  void update(double dt) {
    scrollZ += game.zSpeed * dt;
  }

  @override
  void render(Canvas canvas) {
    final w = game.size.x;
    final h = game.size.y;
    final lw = game.laneW;
    final cx = w / 2;
    final hy = game.horizonY;
    final gy = game.groundY;

    // 1) Sky
    final sky = Rect.fromLTWH(0, 0, w, hy + 2);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF02030A), Color(0xFF0B1030), Color(0xFF3A1060)],
        ).createShader(sky),
    );

    // 2) Far skyline (does not move)
    final skyPaint = Paint()..color = const Color(0xFF0A0E28);
    final windowPaint = Paint()..color = neonCyan.withAlpha(150);
    for (int i = 0; i < skyline.length; i++) {
      final b = skyline[i];
      final r = Rect.fromLTWH(b.left * w, hy - b.height * h, b.width * w, b.height * h);
      canvas.drawRect(r, skyPaint);
      canvas.drawRect(Rect.fromLTWH(r.left + r.width * 0.3, r.top + 6, 3, 3), windowPaint);
    }

    // 3) Ground below the horizon + pink horizon glow
    final ground = Rect.fromLTWH(0, hy, w, h - hy);
    canvas.drawRect(ground, Paint()..color = const Color(0xFF070A1C));
    final glow = Rect.fromLTWH(0, hy - h * 0.06, w, h * 0.12);
    canvas.drawRect(
      glow,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [neonPink.withAlpha(0), neonPink.withAlpha(110), neonPink.withAlpha(0)],
        ).createShader(glow),
    );

    // 4) Road: a triangle from the horizon point down to the bottom of the screen
    final bottomHalfWidth = 1.5 * lw * (h - hy) / (gy - hy);
    final road = Path()
      ..moveTo(cx, hy)
      ..lineTo(cx + bottomHalfWidth, h)
      ..lineTo(cx - bottomHalfWidth, h)
      ..close();
    canvas.drawPath(
      road,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A0F3D), Color(0xFF0A0E2A)],
        ).createShader(Rect.fromLTWH(0, hy, w, h - hy)),
    );

    // 5) Towers, drawn far -> near so near ones cover far ones
    final span = towersPerSide * spacing;
    final items = <_TowerDraw>[];
    for (int i = 0; i < towersPerSide; i++) {
      final z = 0.6 + ((i * spacing - scrollZ) % span);
      items.add(_TowerDraw(z, i, -1)); // left
      items.add(_TowerDraw(z, i, 1)); // right
    }
    items.sort((a, b) => b.z.compareTo(a.z));

    // Wet-road reflections first (under the towers)
    for (final t in items) {
      final fade = ((span + 0.6 - t.z) / 4).clamp(0.0, 1.0);
      final color = towerColors[t.index + (t.side > 0 ? towersPerSide : 0)];
      final baseY = game.screenY(t.z);
      final towerH = towerHeights[t.index] * lw / t.z;
      final edgeX = cx + t.side * 1.5 * lw / t.z;
      final stripW = 0.45 * lw / t.z;
      final left = t.side < 0 ? edgeX : edgeX - stripW;
      canvas.drawRect(
        Rect.fromLTWH(left, baseY, stripW, min(towerH * 0.4, h - baseY)),
        Paint()..color = color.withAlpha((55 * fade).round()),
      );
    }

    for (final t in items) {
      _drawTower(canvas, t);
    }

    // 6) Road edge lines (neon pink) and dashed lane lines
    final edgeGlow = Paint()
      ..color = neonPink.withAlpha(90)
      ..strokeWidth = 9;
    final edge = Paint()
      ..color = neonPink
      ..strokeWidth = 3;
    canvas.drawLine(Offset(cx, hy), Offset(cx - bottomHalfWidth, h), edgeGlow);
    canvas.drawLine(Offset(cx, hy), Offset(cx + bottomHalfWidth, h), edgeGlow);
    canvas.drawLine(Offset(cx, hy), Offset(cx - bottomHalfWidth, h), edge);
    canvas.drawLine(Offset(cx, hy), Offset(cx + bottomHalfWidth, h), edge);

    final offset = scrollZ % 1.0;
    for (int i = 0; i < 16; i++) {
      double near = i + 0.6 - offset;
      final far = near + 0.5;
      if (near < 0.55) near = 0.55;
      if (far <= near) continue;
      final mid = (near + far) / 2;
      final dash = Paint()
        ..color = neonCyan.withAlpha(150)
        ..strokeWidth = (3 / mid).clamp(1.0, 6.0);
      for (final lane in [0.5, 1.5]) {
        canvas.drawLine(
          Offset(game.screenX(lane, near), game.screenY(near)),
          Offset(game.screenX(lane, far), game.screenY(far)),
          dash,
        );
      }
    }
  }

  void _drawTower(Canvas canvas, _TowerDraw t) {
    final lw = game.laneW;
    final cx = game.size.x / 2;
    final fade = ((span + 0.6 - t.z) / 4).clamp(0.0, 1.0);
    final alpha = (255 * fade).round();
    final color = towerColors[t.index + (t.side > 0 ? towersPerSide : 0)];

    final baseY = game.screenY(t.z);
    final tw = 2.0 * lw / t.z; // tower width
    final th = towerHeights[t.index] * lw / t.z; // tower height
    final innerX = cx + t.side * 1.8 * lw / t.z; // side facing the road
    final x = t.side < 0 ? innerX - tw : innerX;
    final rect = Rect.fromLTWH(x, baseY - th, tw, th);

    canvas.drawRect(rect, Paint()..color = const Color(0xFF0B0F26).withAlpha(alpha));

    // Neon signs (horizontal bars)
    final signH = th * 0.05;
    canvas.drawRect(
      Rect.fromLTWH(x + tw * 0.15, rect.top + th * 0.2, tw * 0.7, signH),
      Paint()..color = color.withAlpha(alpha),
    );
    canvas.drawRect(
      Rect.fromLTWH(x + tw * 0.15, rect.top + th * 0.45, tw * 0.5, signH),
      Paint()..color = palette[(t.index + 1) % palette.length].withAlpha(alpha),
    );

    // Glowing vertical edge facing the road
    final lineWidth = (4 / t.z).clamp(1.0, 7.0);
    canvas.drawLine(
      Offset(innerX, rect.top),
      Offset(innerX, baseY),
      Paint()
        ..color = color.withAlpha((90 * fade).round())
        ..strokeWidth = lineWidth * 3,
    );
    canvas.drawLine(
      Offset(innerX, rect.top),
      Offset(innerX, baseY),
      Paint()
        ..color = color.withAlpha(alpha)
        ..strokeWidth = lineWidth,
    );
  }

  double get span => towersPerSide * spacing;
}

class _TowerDraw {
  final double z;
  final int index;
  final int side; // -1 left, +1 right
  _TowerDraw(this.z, this.index, this.side);
}

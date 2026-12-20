import 'package:flutter/material.dart';

// Shared neon colors and small drawing helpers used by the whole app.
const Color neonCyan = Color(0xFF00F0FF);
const Color neonPink = Color(0xFFFF2BD6);
const Color neonPurple = Color(0xFF9D4DFF);
const Color neonBlue = Color(0xFF2F6BFF);
const Color neonYellow = Color(0xFFFFD60A);
const Color darkNavy = Color(0xFF050816);

// Draws a dark rounded box with a glowing colored outline (used for obstacles).
// lineScale makes the outline thinner for far-away (small) objects.
void drawNeonRect(Canvas canvas, Rect rect, Color color, {double lineScale = 1}) {
  final box = RRect.fromRectAndRadius(rect, Radius.circular(6 * lineScale));
  canvas.drawRRect(box, Paint()..color = const Color(0xFF0A0A1E));
  canvas.drawRRect(
    box,
    Paint()
      ..color = color.withAlpha(180)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6 * lineScale
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * lineScale),
  );
  canvas.drawRRect(
    box,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * lineScale,
  );
}

// Glowing text style for titles and the HUD.
TextStyle neonStyle(Color color, double size) {
  return TextStyle(
    color: color,
    fontSize: size,
    fontWeight: FontWeight.bold,
    letterSpacing: 2,
    shadows: [Shadow(color: color, blurRadius: 12)],
  );
}

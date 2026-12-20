import 'dart:math';
import 'package:flutter/material.dart';
import '../neon.dart';

// ALL the artwork of Meesha lives in this one file.
// She is drawn with simple shapes (no image files), so:
//   * drawBack()  = the runner seen from behind (used inside the game)
//   * drawFront() = her standing and facing us (profile screen, menu, icon)
// Both use the same colors, so she always looks like the same character.
// Everything is a fraction of h (her height), so she can be drawn at any size.
class MeeshaArt {
  // ---- Change these colors in the viva to restyle her ----
  static const Color skin = Color(0xFFD9A07A);
  static const Color hair = Color(0xFF2A1250); // deep violet hair
  static const Color hairTip = Color(0xFF00E5FF); // cyan ponytail tip
  static const Color jacket = Color(0xFF5B2A9E); // purple bomber jacket
  static const Color jacketDark = Color(0xFF3F1C73);
  static const Color jacketLight = Color(0xFF7A3FC4);
  static const Color leggings = Color(0xFF1A1F3A);
  static const Color shoeWhite = Color(0xFFF2F2FA);
  static const Color shoeShade = Color(0xFFC9CCE0);

  static Paint fill(Color c) => Paint()..color = c;

  // -------------------- BACK VIEW (running) --------------------
  // phase = running clock (grows with time). Legs/arms/ponytail swing with sin(phase).
  static void drawBack(Canvas canvas, double w, double h,
      {double phase = 0, bool jumping = false, bool sliding = false, bool standing = false}) {
    final cx = w / 2;
    final running = !jumping && !sliding && !standing;
    canvas.save();

    // Body bounces up a little on every step.
    if (running) canvas.translate(0, -sin(phase * 2).abs() * h * 0.02);

    double liftLeft = 0; // how high each foot is lifted
    double liftRight = 0;
    double armLeft = 0.1; // arm swing angle in radians
    double armRight = 0.1;
    if (jumping) {
      liftLeft = h * 0.14;
      liftRight = h * 0.07;
      armLeft = 0.8;
      armRight = 0.8;
    } else if (running) {
      liftLeft = max(0, sin(phase)) * h * 0.13;
      liftRight = max(0, sin(phase + pi)) * h * 0.13;
      armLeft = 0.1 + sin(phase + pi) * 0.5;
      armRight = 0.1 + sin(phase) * 0.5;
    }
    final sway = standing ? 0.0 : sin(phase) * h * 0.05; // ponytail swing

    _leg(canvas, cx - h * 0.075, h, liftLeft, true);
    _leg(canvas, cx + h * 0.075, h, liftRight, false);
    canvas.drawRect(Rect.fromLTRB(cx - h * 0.03, h * 0.19, cx + h * 0.03, h * 0.24), fill(skin)); // neck
    _torsoBack(canvas, cx, h);
    _arm(canvas, cx - h * 0.20, h * 0.255, armLeft, h);
    _arm(canvas, cx + h * 0.20, h * 0.255, -armRight, h);
    _headBack(canvas, cx, h, sway);

    canvas.restore();
  }

  // -------------------- FRONT VIEW (standing) --------------------
  static void drawFront(Canvas canvas, double w, double h) {
    final cx = w / 2;

    // Ponytail hanging behind her right shoulder
    _ponytail(canvas, cx + h * 0.06, h * 0.07, h, h * 0.10);

    _leg(canvas, cx - h * 0.075, h, 0, true);
    _leg(canvas, cx + h * 0.075, h, 0, false);
    canvas.drawRect(Rect.fromLTRB(cx - h * 0.03, h * 0.19, cx + h * 0.03, h * 0.24), fill(skin)); // neck

    // Bomber jacket (front)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(cx - h * 0.19, h * 0.22, cx + h * 0.19, h * 0.50), Radius.circular(h * 0.07)),
      fill(jacket),
    );
    // Dark top under the open jacket
    canvas.drawRect(Rect.fromLTRB(cx - h * 0.05, h * 0.23, cx + h * 0.05, h * 0.47), fill(const Color(0xFF0E1226)));
    // Pink zip edges
    final zip = Paint()
      ..color = neonPink
      ..strokeWidth = h * 0.008;
    canvas.drawLine(Offset(cx - h * 0.05, h * 0.23), Offset(cx - h * 0.05, h * 0.47), zip);
    canvas.drawLine(Offset(cx + h * 0.05, h * 0.23), Offset(cx + h * 0.05, h * 0.47), zip);
    // Hem band and chest patch
    canvas.drawRect(Rect.fromLTRB(cx - h * 0.19, h * 0.47, cx + h * 0.19, h * 0.50), fill(jacketDark));
    canvas.drawCircle(Offset(cx - h * 0.12, h * 0.31), h * 0.02, fill(neonCyan));
    // Collar
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, h * 0.225), width: h * 0.18, height: h * 0.04), fill(jacketDark));

    _arm(canvas, cx - h * 0.20, h * 0.255, 0.1, h);
    _arm(canvas, cx + h * 0.20, h * 0.255, -0.1, h);
    _headFront(canvas, cx, h);
  }

  // -------------------- Shared body parts --------------------
  static void _leg(Canvas canvas, double x, double h, double lift, bool isLeft) {
    final top = h * 0.47;
    final footY = h * 0.92 - lift;
    // Leggings
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(x - h * 0.06, top, x + h * 0.06, footY), Radius.circular(h * 0.03)),
      fill(leggings),
    );
    // Cyan side stripe (on the outer side of the leg)
    final stripeX = isLeft ? x - h * 0.06 : x + h * 0.045;
    canvas.drawRect(Rect.fromLTWH(stripeX, top + h * 0.02, h * 0.015, footY - top - h * 0.04), fill(neonCyan));
    // White sneaker
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(x - h * 0.08, footY - h * 0.01, x + h * 0.08, footY + h * 0.065),
          Radius.circular(h * 0.03)),
      fill(shoeWhite),
    );
    canvas.drawRect(Rect.fromLTRB(x - h * 0.08, footY + h * 0.03, x + h * 0.08, footY + h * 0.05), fill(shoeShade));
    // Pink neon sole
    canvas.drawRect(Rect.fromLTRB(x - h * 0.08, footY + h * 0.05, x + h * 0.08, footY + h * 0.068), fill(neonPink));
  }

  static void _torsoBack(Canvas canvas, double cx, double h) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(cx - h * 0.19, h * 0.22, cx + h * 0.19, h * 0.50), Radius.circular(h * 0.07)),
      fill(jacket),
    );
    // Neon stripes across the back
    canvas.drawRect(Rect.fromLTRB(cx - h * 0.19, h * 0.30, cx + h * 0.19, h * 0.315), fill(neonPink));
    canvas.drawRect(Rect.fromLTRB(cx - h * 0.19, h * 0.33, cx + h * 0.19, h * 0.338), fill(neonCyan));
    // Back emblem: pink ring with a cyan dot
    canvas.drawCircle(
      Offset(cx, h * 0.40),
      h * 0.05,
      Paint()
        ..color = neonPink
        ..style = PaintingStyle.stroke
        ..strokeWidth = h * 0.012,
    );
    canvas.drawCircle(Offset(cx, h * 0.40), h * 0.018, fill(neonCyan));
    // Hem band and collar
    canvas.drawRect(Rect.fromLTRB(cx - h * 0.19, h * 0.47, cx + h * 0.19, h * 0.50), fill(jacketDark));
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, h * 0.225), width: h * 0.18, height: h * 0.05), fill(jacketDark));
  }

  static void _arm(Canvas canvas, double pivotX, double pivotY, double angle, double h) {
    canvas.save();
    canvas.translate(pivotX, pivotY);
    canvas.rotate(angle); // swing around the shoulder
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(-h * 0.04, 0, h * 0.04, h * 0.21), Radius.circular(h * 0.035)),
      fill(jacketLight),
    );
    canvas.drawRect(Rect.fromLTRB(-h * 0.04, h * 0.19, h * 0.04, h * 0.22), fill(neonPink)); // pink cuff
    canvas.drawCircle(Offset(0, h * 0.25), h * 0.032, fill(skin)); // hand
    canvas.restore();
  }

  // A ponytail: a thick curved line that fades from violet to cyan.
  static void _ponytail(Canvas canvas, double startX, double startY, double h, double sway) {
    final path = Path()
      ..moveTo(startX, startY)
      ..quadraticBezierTo(startX + sway * 0.6, h * 0.18, startX + sway, h * 0.31);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = h * 0.07
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [hair, hair, hairTip],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromLTWH(startX - h * 0.15, startY, h * 0.3, h * 0.27)),
    );
    // Pink hair tie
    canvas.drawRect(Rect.fromCenter(center: Offset(startX, startY + h * 0.035), width: h * 0.06, height: h * 0.014), fill(neonPink));
  }

  static void _headBack(Canvas canvas, double cx, double h, double sway) {
    canvas.drawCircle(Offset(cx - h * 0.095, h * 0.13), h * 0.022, fill(skin)); // ears
    canvas.drawCircle(Offset(cx + h * 0.095, h * 0.13), h * 0.022, fill(skin));
    canvas.drawCircle(Offset(cx, h * 0.115), h * 0.095, fill(hair)); // hair
    canvas.drawRect(Rect.fromLTWH(cx - h * 0.09, h * 0.10, h * 0.03, h * 0.012), fill(hairTip)); // clips
    canvas.drawRect(Rect.fromLTWH(cx - h * 0.085, h * 0.12, h * 0.03, h * 0.012), fill(hairTip));
    _ponytail(canvas, cx, h * 0.05, h, sway); // ponytail swings over the back of her head
  }

  static void _headFront(Canvas canvas, double cx, double h) {
    canvas.drawCircle(Offset(cx, h * 0.105), h * 0.098, fill(hair)); // hair behind the face
    canvas.drawCircle(Offset(cx, h * 0.125), h * 0.078, fill(skin)); // face
    // Bangs and side locks
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, h * 0.065), width: h * 0.19, height: h * 0.07), fill(hair));
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - h * 0.075, h * 0.115), width: h * 0.03, height: h * 0.08), fill(hair));
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + h * 0.075, h * 0.115), width: h * 0.03, height: h * 0.08), fill(hair));
    // Eyes
    for (final dx in [-0.03, 0.03]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(cx + h * dx, h * 0.13), width: h * 0.022, height: h * 0.03), fill(const Color(0xFF1B1030)));
      canvas.drawCircle(Offset(cx + h * dx + h * 0.004, h * 0.122), h * 0.005, fill(Colors.white));
      canvas.drawCircle(Offset(cx + h * dx * 1.7, h * 0.152), h * 0.012, fill(neonPink.withAlpha(70))); // cheeks
    }
    // Smile
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, h * 0.158), width: h * 0.03, height: h * 0.02),
      0,
      pi,
      false,
      Paint()
        ..color = neonPink
        ..style = PaintingStyle.stroke
        ..strokeWidth = h * 0.006,
    );
    // Cyan hair clip
    canvas.drawRect(Rect.fromLTWH(cx + h * 0.055, h * 0.08, h * 0.035, h * 0.012), fill(hairTip));
  }
}

// ---- Small widgets that show the artwork in normal Flutter screens ----

class _FrontPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => MeeshaArt.drawFront(canvas, size.width, size.height);
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) =>
      MeeshaArt.drawBack(canvas, size.width, size.height, standing: true);
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Zoomed-in face for the small round icon.
class _FacePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, s, s),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B1030), Color(0xFF3A1060)],
        ).createShader(Rect.fromLTWH(0, 0, s, s)),
    );
    final h = s * 3.4; // draw her big, then only her head and shoulders fit
    final w = h * 0.6;
    canvas.translate(s / 2 - w / 2, s * 0.52 - h * 0.125);
    MeeshaArt.drawFront(canvas, w, h);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Meesha standing (used on the main menu).
class MeeshaStanding extends StatelessWidget {
  final double height;
  const MeeshaStanding({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(height * 0.6, height), painter: _FrontPainter());
  }
}

// Round face icon (used on the main menu to open the profile).
class MeeshaFaceIcon extends StatelessWidget {
  final double size;
  const MeeshaFaceIcon({super.key, this.size = 52});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: neonPink, width: 2),
        boxShadow: [BoxShadow(color: neonPink.withAlpha(120), blurRadius: 10)],
      ),
      child: ClipOval(child: CustomPaint(size: Size(size, size), painter: _FacePainter())),
    );
  }
}

// Meesha that turns when you drag left/right (front <-> back).
// The turn is a trick: we squash her width with cos(angle) and swap to the
// back view when she has turned more than 90 degrees.
class MeeshaTurntable extends StatefulWidget {
  const MeeshaTurntable({super.key});

  @override
  State<MeeshaTurntable> createState() => _MeeshaTurntableState();
}

class _MeeshaTurntableState extends State<MeeshaTurntable> {
  double angle = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) => setState(() => angle += details.delta.dx * 0.03),
      child: LayoutBuilder(
        builder: (context, box) {
          final h = box.maxHeight * 0.92;
          final turn = cos(angle);
          final showBack = turn < 0;
          return Center(
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(max(0.06, turn.abs()), 1, 1),
              child: CustomPaint(
                size: Size(h * 0.6, h),
                painter: showBack ? _BackPainter() : _FrontPainter(),
              ),
            ),
          );
        },
      ),
    );
  }
}

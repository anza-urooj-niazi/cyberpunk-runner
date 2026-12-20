import 'package:flutter/material.dart';
import '../neon.dart';

// A reusable glowing button used on all screens.
class NeonButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onPressed;

  const NeonButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color = neonCyan,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 230,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
          boxShadow: [BoxShadow(color: color.withAlpha(120), blurRadius: 14)],
        ),
        child: Center(child: Text(text, style: neonStyle(color, 18))),
      ),
    );
  }
}

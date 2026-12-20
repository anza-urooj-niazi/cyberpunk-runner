import 'package:flutter/material.dart';
import '../game/meesha_art.dart';
import '../neon.dart';

// Character profile: Meesha on the LEFT (drag to turn her), name and story on the RIGHT.
class CharacterProfileScreen extends StatelessWidget {
  const CharacterProfileScreen({super.key});

  // Change these texts freely in the viva.
  static const String characterName = 'MEESHA';
  static const String characterAlias = 'a.k.a. "NEON FOX"';
  static const String role = 'NIGHT COURIER  |  AGE 18';
  static const String backstory =
      'Meesha grew up among the sky bridges of Voltara, a city that never '
      'turns off its lights. At sixteen she became an underground courier, '
      'carrying sealed data chips past corporate patrol drones.\n\n'
      'Her sneakers are custom-built with neon soles. She says the glow '
      'keeps her fast.\n\n'
      'Every coin she grabs on the night lanes brings her closer to the day '
      'she can leave the city and see a real sunrise.';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF02030A), Color(0xFF0B1030), Color(0xFF2A0F4D)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: neonCyan, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                  child: Row(
                    children: [
                      // LEFT: Meesha in a cyan neon frame. Drag left/right to turn her.
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: neonCyan, width: 2),
                                  boxShadow: [BoxShadow(color: neonCyan.withAlpha(120), blurRadius: 16)],
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Color(0xFF0B1030), Color(0xFF3A1060)],
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: const MeeshaTurntable(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('DRAG TO TURN', style: neonStyle(neonPink, 11)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      // RIGHT: name and story
                      Expanded(
                        flex: 5,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(characterName, style: neonStyle(neonPink, 28)),
                              const SizedBox(height: 4),
                              Text(characterAlias, style: neonStyle(neonCyan, 14)),
                              const SizedBox(height: 14),
                              Text(role, style: neonStyle(neonYellow, 12)),
                              const SizedBox(height: 14),
                              const Text(
                                backstory,
                                style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../game/meesha_art.dart';
import '../neon.dart';
import '../services/storage_service.dart';
import 'character_profile_screen.dart';
import 'game_screen.dart';
import 'neon_button.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  int highScore = 0;
  int totalCoins = 0;

  @override
  void initState() {
    super.initState();
    loadSavedData();
  }

  // Read the saved numbers from the phone and redraw the screen.
  Future<void> loadSavedData() async {
    final score = await StorageService.loadHighScore();
    final coins = await StorageService.loadCoins();
    setState(() {
      highScore = score;
      totalCoins = coins;
    });
  }

  Future<void> openGame() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen()));
    loadSavedData(); // refresh numbers when we come back from the game
  }

  void openProfile() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const CharacterProfileScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    final isLandscape = screen.width > screen.height;

    // Title, play button and numbers
    final menuColumn = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('CYBERPUNK', style: neonStyle(neonCyan, isLandscape ? 30 : 38)),
        Text('RUNNER', style: neonStyle(neonPink, isLandscape ? 36 : 44)),
        SizedBox(height: isLandscape ? 16 : 30),
        NeonButton(text: 'PLAY', color: neonCyan, onPressed: openGame),
        const SizedBox(height: 14),
        Text('HIGH SCORE: $highScore', style: neonStyle(Colors.white, 16)),
        const SizedBox(height: 6),
        Text('COINS: $totalCoins', style: neonStyle(neonYellow, 16)),
      ],
    );

    // Portrait: character at the bottom, menu on top.
    // Landscape: menu on the left, character on the right.
    final Widget content = isLandscape
        ? Row(
            children: [
              Expanded(child: Center(child: SingleChildScrollView(child: menuColumn))),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: MeeshaStanding(height: screen.height * 0.85),
                ),
              ),
            ],
          )
        : Stack(
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: MeeshaStanding(height: screen.height * 0.42),
              ),
              Padding(
                padding: EdgeInsets.only(top: screen.height * 0.08),
                child: Align(alignment: Alignment.topCenter, child: menuColumn),
              ),
            ],
          );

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
          child: Stack(
            children: [
              content,
              // Small character icon -> opens the profile
              Positioned(
                top: 12,
                right: 16,
                child: GestureDetector(
                  onTap: openProfile,
                  child: const MeeshaFaceIcon(size: 52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:shared_preferences/shared_preferences.dart';

// Saves and loads the high score and total coins on the phone.
// SharedPreferences stores small key-value pairs. All calls are async,
// so we use "await" to wait for the phone's storage to answer.
class StorageService {
  static const String _highScoreKey = 'highScore';
  static const String _coinsKey = 'totalCoins';

  static Future<int> loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_highScoreKey) ?? 0; // 0 on first launch
  }

  static Future<void> saveHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_highScoreKey, score);
  }

  static Future<int> loadCoins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_coinsKey) ?? 0;
  }

  static Future<void> saveCoins(int coins) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_coinsKey, coins);
  }
}

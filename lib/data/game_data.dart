import 'package:shared_preferences/shared_preferences.dart';

class GameData {
  static const String _firstLaunchKey = 'first_launch_shown';
  static const String _unlockedLevelKey = 'unlocked_level';
  static const String _gemsCollectedKey = 'gems_collected_level_';
  static const String _totalScoreKey = 'total_score';

  static Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_firstLaunchKey) ?? false);
  }

  static Future<void> markFirstLaunchDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstLaunchKey, true);
  }

  static Future<int> getUnlockedLevel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_unlockedLevelKey) ?? 1;
  }

  static Future<void> unlockLevel(int level) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_unlockedLevelKey) ?? 1;
    if (level > current) {
      await prefs.setInt(_unlockedLevelKey, level);
    }
  }

  static const String _timeKey = 'time_level_';
  static const String _deathsKey = 'deaths_level_';

  static Future<int> getGemsCollected(int level) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_gemsCollectedKey$level') ?? 0;
  }

  static Future<void> saveGemsCollected(int level, int gems) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt('$_gemsCollectedKey$level') ?? 0;
    if (gems > current) {
      await prefs.setInt('$_gemsCollectedKey$level', gems);
    }
  }

  static Future<double> getBestTime(int level) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('$_timeKey$level') ?? 0.0;
  }

  static Future<void> saveTime(int level, double time) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getDouble('$_timeKey$level') ?? double.maxFinite;
    // Save if it's the first time or faster
    if (time > 0 && (current == 0.0 || time < current)) {
      await prefs.setDouble('$_timeKey$level', time);
    }
  }

  static Future<int> getDeaths(int level) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_deathsKey$level') ?? 0;
  }

  static Future<void> saveDeaths(int level, int deaths) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt('$_deathsKey$level') ?? 999;
    // Save if it's the first time or less deaths
    if (deaths < current || current == 999) {
      await prefs.setInt('$_deathsKey$level', deaths);
    }
  }

  static Future<int> getTotalScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalScoreKey) ?? 0;
  }

  static Future<void> addScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_totalScoreKey) ?? 0;
    await prefs.setInt(_totalScoreKey, current + score);
  }
}

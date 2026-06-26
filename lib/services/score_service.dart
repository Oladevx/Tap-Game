import 'package:shared_preferences/shared_preferences.dart';

class ScoreService {
  static const String _bestScoreKey = 'best_score';

  /// Loads the persisted best score. Defaults to 0 if not found.
  static Future<int> getBestScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_bestScoreKey) ?? 0;
    } catch (_) {
      // Return 0 if storage is unavailable or errors (e.g. in basic tests without mocks)
      return 0;
    }
  }

  /// Persists a new best score.
  static Future<void> saveBestScore(int score) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_bestScoreKey, score);
    } catch (_) {
      // Fail silently if storage is unavailable
    }
  }

  // Upgrade persistence keys
  static const String _coinsKey = 'danfo_coins';
  static const String _engineKey = 'engine_level';
  static const String _tireKey = 'tire_level';
  static const String _shieldKey = 'shield_level';

  static Future<int> getCoins() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_coinsKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> saveCoins(int coins) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_coinsKey, coins);
    } catch (_) {}
  }

  static Future<int> getEngineLevel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_engineKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> saveEngineLevel(int level) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_engineKey, level);
    } catch (_) {}
  }

  static Future<int> getTireLevel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_tireKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> saveTireLevel(int level) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_tireKey, level);
    } catch (_) {}
  }

  static Future<int> getShieldLevel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_shieldKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> saveShieldLevel(int level) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_shieldKey, level);
    } catch (_) {}
  }

  static const String _citiesKey = 'unlocked_cities';

  static Future<List<String>> getUnlockedCities() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_citiesKey) ?? ['lagos'];
    } catch (_) {
      return ['lagos'];
    }
  }

  static Future<void> saveUnlockedCities(List<String> cities) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_citiesKey, cities);
    } catch (_) {}
  }

  // Skin and sound muting persistence keys
  static const String _selectedSkinKey = 'selected_skin';
  static const String _unlockedSkinsKey = 'unlocked_skins';
  static const String _isMutedKey = 'is_muted';

  static Future<String> getSelectedSkin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_selectedSkinKey) ?? 'yellow';
    } catch (_) {
      return 'yellow';
    }
  }

  static Future<void> saveSelectedSkin(String skin) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_selectedSkinKey, skin);
    } catch (_) {}
  }

  static Future<List<String>> getUnlockedSkins() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_unlockedSkinsKey) ?? ['yellow'];
    } catch (_) {
      return ['yellow'];
    }
  }

  static Future<void> saveUnlockedSkins(List<String> skins) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_unlockedSkinsKey, skins);
    } catch (_) {}
  }

  static Future<bool> getIsMuted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_isMutedKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> saveIsMuted(bool isMuted) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isMutedKey, isMuted);
    } catch (_) {}
  }

  // Vehicle selection persistence keys
  static const String _selectedVehicleKey = 'selected_vehicle';
  static const String _unlockedVehiclesKey = 'unlocked_vehicles';

  static Future<String> getSelectedVehicle() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_selectedVehicleKey) ?? 'danfo';
    } catch (_) {
      return 'danfo';
    }
  }

  static Future<void> saveSelectedVehicle(String vehicle) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_selectedVehicleKey, vehicle);
    } catch (_) {}
  }

  static Future<List<String>> getUnlockedVehicles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_unlockedVehiclesKey) ?? ['danfo'];
    } catch (_) {
      return ['danfo'];
    }
  }

  static Future<void> saveUnlockedVehicles(List<String> vehicles) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_unlockedVehiclesKey, vehicles);
    } catch (_) {}
  }
}

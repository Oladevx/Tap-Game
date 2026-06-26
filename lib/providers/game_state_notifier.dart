import 'package:flutter/foundation.dart';
import '../services/score_service.dart';
import '../services/audio_synth.dart';

class GameStateNotifier extends ChangeNotifier {
  int _score = 0;
  int _bestScore = 0;
  bool _isGameOver = false;
  int _gameOverCount = 0;

  // Garage Shop Upgrades
  int _danfoCoins = 0;
  int _engineLevel = 0;
  int _tireLevel = 0;
  int _shieldLevel = 0;

  // Garage Shop Skins
  String _selectedSkin = 'yellow';
  List<String> _unlockedSkins = ['yellow'];

  // Sound muting
  bool _isMuted = false;

  final Set<int> _achievedMilestones = {};
  String? _activeMilestoneText;

  // Pause State
  bool _isPaused = false;

  // Route progression unlocked cities
  List<String> _unlockedCities = ['lagos'];

  // Danfo Radio & Passenger Quest
  int _passengers = 0;
  int _radioChannel = 0; // 0: Afro-fusion, 1: Fuji Heat, 2: Chill Highlife

  // Vehicles & Power-up Timers
  String _selectedVehicle = 'danfo';
  List<String> _unlockedVehicles = ['danfo'];
  double _magnetTimeLeft = 0.0;
  double _escortTimeLeft = 0.0;

  // Selectable Game Mode
  String _gameMode = 'lagos_city';

  int get score => _score;
  int get passengers => _passengers;
  int get radioChannel => _radioChannel;
  int get bestScore => _bestScore;
  bool get isGameOver => _isGameOver;
  int get gameOverCount => _gameOverCount;
  String? get activeMilestoneText => _activeMilestoneText;

  // Pause getter
  bool get isPaused => _isPaused;

  // Cities getter
  List<String> get unlockedCities => _unlockedCities;

  // Upgrade getters
  int get danfoCoins => _danfoCoins;
  int get engineLevel => _engineLevel;
  int get tireLevel => _tireLevel;
  int get shieldLevel => _shieldLevel;

  // Skin & Mute getters
  String get selectedSkin => _selectedSkin;
  List<String> get unlockedSkins => _unlockedSkins;
  bool get isMuted => _isMuted;

  // Vehicle & Power-up getters
  String get selectedVehicle => _selectedVehicle;
  List<String> get unlockedVehicles => _unlockedVehicles;
  double get magnetTimeLeft => _magnetTimeLeft;
  double get escortTimeLeft => _escortTimeLeft;
  bool get isMagnetActive => _magnetTimeLeft > 0.0;
  bool get isEscortActive => _escortTimeLeft > 0.0;
  String get gameMode => _gameMode;

  static const Map<String, int> cityMilestones = {
    'lagos': 0,
    'ibadan': 200,
    'benin': 500,
    'enugu': 900,
    'calabar': 1200,
    'ph': 1600,
    'lokoja': 2000,
    'abuja': 2400,
    'kaduna': 2800,
    'kano': 3200,
    'zaria': 3600,
    'katsina': 4000,
    'sokoto': 4500,
    'cotonou': 5000,
    'lome': 5500,
    'accra': 6000,
    'abidjan': 7000,
  };

  static const Map<String, int> cityRewards = {
    'lagos': 0,
    'ibadan': 50,
    'benin': 100,
    'enugu': 150,
    'calabar': 180,
    'ph': 220,
    'lokoja': 260,
    'abuja': 350,
    'kaduna': 420,
    'kano': 500,
    'zaria': 600,
    'katsina': 750,
    'sokoto': 1000,
    'cotonou': 1200,
    'lome': 1500,
    'accra': 2000,
    'abidjan': 3000,
  };

  static const Map<int, String> _milestoneMessages = {
    100: 'Omo you dey try!',
    250: 'E don do! You too much!',
    500: 'Na you be oga driver!',
    1000: 'LEGEND FOR LAGOS!',
    2000: 'UNTOUCHABLE!',
  };

  static const Map<int, String> _spokenMilestoneMessages = {
    100: 'Omo see you! You dey ball like say you sabi this road well well!',
    250: 'E don do! Ah ah, you too much! Keep am going like that!',
    500: 'Ehn ehn! You dey try oh! Na you be oga driver!',
    1000: 'Ha! No shaking! You be legend for this Lagos road!',
    2000: 'Ha! No shaking! You be legend for this Lagos road!',
  };

  double _milestoneToastTimeLeft = 0.0;

  /// Loads the best score, garage upgrades, unlocked cities, skins, and mute state from persistent storage.
  Future<void> initialize() async {
    _bestScore = await ScoreService.getBestScore();
    _danfoCoins = await ScoreService.getCoins();
    _engineLevel = await ScoreService.getEngineLevel();
    _tireLevel = await ScoreService.getTireLevel();
    _shieldLevel = await ScoreService.getShieldLevel();
    _unlockedCities = await ScoreService.getUnlockedCities();
    _selectedSkin = await ScoreService.getSelectedSkin();
    _unlockedSkins = await ScoreService.getUnlockedSkins();
    _selectedVehicle = await ScoreService.getSelectedVehicle();
    _unlockedVehicles = await ScoreService.getUnlockedVehicles();
    _isMuted = await ScoreService.getIsMuted();
    AudioSynth.setMuted(_isMuted);
    notifyListeners();
  }

  /// Ticks down the milestone toast using virtual game frame dt.
  void tickMilestoneToast(double dt) {
    if (_activeMilestoneText != null) {
      _milestoneToastTimeLeft -= dt;
      if (_milestoneToastTimeLeft <= 0) {
        _activeMilestoneText = null;
        _milestoneToastTimeLeft = 0.0;
        notifyListeners();
      }
    }
  }

  /// Helper to get the active city for a given score/distance.
  String getActiveCityForScore(int currentScore) {
    if (currentScore >= 7000) return 'abidjan';
    if (currentScore >= 6000) return 'accra';
    if (currentScore >= 5500) return 'lome';
    if (currentScore >= 5000) return 'cotonou';
    if (currentScore >= 4500) return 'sokoto';
    if (currentScore >= 4000) return 'katsina';
    if (currentScore >= 3600) return 'zaria';
    if (currentScore >= 3200) return 'kano';
    if (currentScore >= 2800) return 'kaduna';
    if (currentScore >= 2400) return 'abuja';
    if (currentScore >= 2000) return 'lokoja';
    if (currentScore >= 1600) return 'ph';
    if (currentScore >= 1200) return 'calabar';
    if (currentScore >= 900) return 'enugu';
    if (currentScore >= 500) return 'benin';
    if (currentScore >= 200) return 'ibadan';
    return 'lagos';
  }

  /// Updates the score while the game is active and checks milestones/city border crossings.
  void updateScore(int newScore) {
    if (_isGameOver || _isPaused) return;
    
    // Apply Tire Level multiplier (increases score gain rate by 12% per level)
    double multiplier = 1.0 + (_tireLevel * 0.12);
    if (_selectedVehicle == 'bicycle') {
      multiplier *= 1.5;
    }
    final adjustedScore = (newScore * multiplier).toInt();

    if (_score != adjustedScore) {
      _score = adjustedScore;

      // Check for newly crossed cities
      for (final city in cityMilestones.keys) {
        final threshold = cityMilestones[city]!;
        if (_score >= threshold && !_unlockedCities.contains(city)) {
          _unlockedCities.add(city);
          ScoreService.saveUnlockedCities(_unlockedCities);
          
          final coinsReward = cityRewards[city]!;
          if (coinsReward > 0) {
            _danfoCoins += coinsReward;
            ScoreService.saveCoins(_danfoCoins);
          }
          
          // Drop off passengers and calculate reward
          final dropOffReward = dropOffPassengers();
          if (dropOffReward > 0) {
            _activeMilestoneText = "WELCOME TO ${city.toUpperCase()}!\n+$dropOffReward COINS FOR PASSENGERS!";
          } else {
            _activeMilestoneText = "WELCOME TO ${city.toUpperCase()}!";
          }
          _milestoneToastTimeLeft = 3.0; // Show for 3 seconds
          AudioSynth.playMilestone();
          
          // Custom spoken callout
          if (city == 'ibadan') AudioSynth.speak("Ibadan! Ibadan straight! Enter with your change oh!");
          else if (city == 'benin') AudioSynth.speak("Benin! Benin, drop your load, make we go!");
          else if (city == 'enugu') AudioSynth.speak("Enugu, Coal City! No block road!");
          else if (city == 'calabar') AudioSynth.speak("Calabar Canaan! Clean city, no throw dirt!");
          else if (city == 'ph') AudioSynth.speak("P H City! Shine your eye for here!");
          else if (city == 'lokoja') AudioSynth.speak("Lokoja confluence! Stop for fish and water!");
          else if (city == 'abuja') AudioSynth.speak("Abuja! Capital City! Hold your seatbelt!");
          else if (city == 'kaduna') AudioSynth.speak("Kaduna! Crocodile city, enter with your change!");
          else if (city == 'kano') AudioSynth.speak("Kano! Sannu da zuwa! Sannu da zuwa!");
          else if (city == 'zaria') AudioSynth.speak("Zaria city! Center of learning, buy groundnut and rest!");
          else if (city == 'katsina') AudioSynth.speak("Katsina! Home of hospitality, feel at home!");
          else if (city == 'sokoto') AudioSynth.speak("Sokoto! Seat of Caliphate, peace and blessings!");
          else if (city == 'cotonou') AudioSynth.speak("Cotonou border! Park make I check change!");
          else if (city == 'lome') AudioSynth.speak("Lome Togo! Welcome to Togo, hold your passport!");
          else if (city == 'accra') AudioSynth.speak("Accra Ghana! Gateway to West Africa!");
          else if (city == 'abidjan') AudioSynth.speak("Abidjan Cote d'Ivoire! Final bus stop, everybody drop!");
          
          notifyListeners();
        }
      }

      // Check for newly crossed generic milestones
      for (final milestone in _milestoneMessages.keys) {
        if (_score >= milestone && !_achievedMilestones.contains(milestone)) {
          _achievedMilestones.add(milestone);
          _activeMilestoneText = _milestoneMessages[milestone];
          _milestoneToastTimeLeft = 1.5; // Toast duration: 1.5 seconds
          AudioSynth.playMilestone();
          AudioSynth.speak(_spokenMilestoneMessages[milestone] ?? _activeMilestoneText!);
          break;
        }
      }

      notifyListeners();
    }
  }

  /// Triggers the game-over state, updates final score, and saves bestScore if exceeded.
  void gameOver(int finalScore) {
    if (_isGameOver) return;
    _isGameOver = true;
    _isPaused = false;

    // Apply Tire multiplier to final score
    double multiplier = 1.0 + (_tireLevel * 0.12);
    if (_selectedVehicle == 'bicycle') {
      multiplier *= 1.5;
    }
    _score = (finalScore * multiplier).toInt();

    if (_score > _bestScore) {
      _bestScore = _score;
      ScoreService.saveBestScore(_bestScore);
    }
    _gameOverCount++;

    // Earn Danfo Coins (1 coin per 10 points)
    final earnedCoins = (_score / 10).toInt();
    if (earnedCoins > 0) {
      _danfoCoins += earnedCoins;
      ScoreService.saveCoins(_danfoCoins);
    }

    AudioSynth.playCrash();
    AudioSynth.speak("Chineke! See as you don jam oh! Wetin happen now? Oya comot!");

    notifyListeners();
  }

  /// Toggles game pause state.
  void togglePause() {
    if (_isGameOver) return;
    _isPaused = !_isPaused;
    if (_isPaused) {
      AudioSynth.speak("Oga wait small! Park make I check change!");
    }
    notifyListeners();
  }

  /// Sets explicitly the game pause state.
  void setPause(bool paused) {
    if (_isGameOver) return;
    _isPaused = paused;
    notifyListeners();
  }

  /// Resets the score, pause state, and game status when restarting.
  void reset() {
    _score = 0;
    _isGameOver = false;
    _isPaused = false;
    _achievedMilestones.clear();
    _activeMilestoneText = null;
    _milestoneToastTimeLeft = 0.0;
    _passengers = 0;
    _magnetTimeLeft = 0.0;
    _escortTimeLeft = 0.0;
    notifyListeners();
  }

  /// Sets the active game mode challenge.
  void setGameMode(String mode) {
    _gameMode = 'lagos_city';
    notifyListeners();
  }

  /// Returns the starting score offset for the selected game mode.
  int getStartingScoreForMode() {
    return 0;
  }

  /// Returns the cost to upgrade a level (costs: 15, 30, 45, 60, 75 coins)
  int getUpgradeCost(int currentLevel) {
    if (currentLevel >= 5) return 999999;
    return (currentLevel + 1) * 15;
  }

  /// Buys an upgrade if the player has enough coins.
  bool buyUpgrade(String type) {
    int cost = 0;
    if (type == 'engine') {
      if (_engineLevel >= 5) return false;
      cost = getUpgradeCost(_engineLevel);
      if (_danfoCoins >= cost) {
        _danfoCoins -= cost;
        _engineLevel++;
        ScoreService.saveCoins(_danfoCoins);
        ScoreService.saveEngineLevel(_engineLevel);
        AudioSynth.speak("Correct! See as your moto don fresh! Na levels!");
        notifyListeners();
        return true;
      }
    } else if (type == 'tire') {
      if (_tireLevel >= 5) return false;
      cost = getUpgradeCost(_tireLevel);
      if (_danfoCoins >= cost) {
        _danfoCoins -= cost;
        _tireLevel++;
        ScoreService.saveCoins(_danfoCoins);
        ScoreService.saveTireLevel(_tireLevel);
        AudioSynth.speak("Correct! See as your moto don fresh! Na levels!");
        notifyListeners();
        return true;
      }
    } else if (type == 'shield') {
      if (_shieldLevel >= 1) return false;
      cost = 40; // Shield costs a flat 40 coins
      if (_danfoCoins >= cost) {
        _danfoCoins -= cost;
        _shieldLevel = 1;
        ScoreService.saveCoins(_danfoCoins);
        ScoreService.saveShieldLevel(_shieldLevel);
        AudioSynth.speak("Correct! See as your moto don fresh! Na levels!");
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  /// Consumes the shield when the player collides with an obstacle.
  void consumeShield() {
    if (_shieldLevel > 0) {
      _shieldLevel = 0;
      ScoreService.saveShieldLevel(0);
      notifyListeners();
    }
  }

  /// Resets all upgrades and coins, locking cities except Lagos, and resetting custom skins.
  void resetUpgrades() {
    _danfoCoins = 0;
    _engineLevel = 0;
    _tireLevel = 0;
    _shieldLevel = 0;
    _unlockedCities = ['lagos'];
    _selectedSkin = 'yellow';
    _unlockedSkins = ['yellow'];
    _selectedVehicle = 'danfo';
    _unlockedVehicles = ['danfo'];
    ScoreService.saveCoins(0);
    ScoreService.saveEngineLevel(0);
    ScoreService.saveTireLevel(0);
    ScoreService.saveShieldLevel(0);
    ScoreService.saveUnlockedCities(['lagos']);
    ScoreService.saveSelectedSkin('yellow');
    ScoreService.saveUnlockedSkins(['yellow']);
    ScoreService.saveSelectedVehicle('danfo');
    ScoreService.saveUnlockedVehicles(['danfo']);
    notifyListeners();
  }

  /// Buys a vehicle skin if the player has enough coins.
  bool buySkin(String skinId, int cost) {
    if (_unlockedSkins.contains(skinId)) return false;
    if (_danfoCoins >= cost) {
      _danfoCoins -= cost;
      _unlockedSkins.add(skinId);
      ScoreService.saveCoins(_danfoCoins);
      ScoreService.saveUnlockedSkins(_unlockedSkins);
      AudioSynth.speak("Correct! See your new ride! Motor don set!");
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Equips a vehicle skin.
  void selectSkin(String skinId) {
    if (_unlockedSkins.contains(skinId)) {
      _selectedSkin = skinId;
      ScoreService.saveSelectedSkin(skinId);
      notifyListeners();
    }
  }

  /// Toggles sound mute state.
  void toggleMute() {
    _isMuted = !_isMuted;
    ScoreService.saveIsMuted(_isMuted);
    AudioSynth.setMuted(_isMuted);
    notifyListeners();
  }

  /// Collects a road coin.
  void collectCoin() {
    _danfoCoins += 1;
    ScoreService.saveCoins(_danfoCoins);
    AudioSynth.playCoin();
    notifyListeners();
  }

  /// Deducts coins (for example, when Agbero tax collector steals them)
  void loseCoins(int amount) {
    if (_danfoCoins > 0) {
      _danfoCoins = (_danfoCoins - amount).clamp(0, 9999999);
      ScoreService.saveCoins(_danfoCoins);
      notifyListeners();
    }
  }

  void addPassenger() {
    _passengers += 1;
    notifyListeners();
  }

  int dropOffPassengers() {
    final count = _passengers;
    if (count > 0) {
      final reward = count * 10; // 10 coins per passenger
      _danfoCoins += reward;
      ScoreService.saveCoins(_danfoCoins);
      _passengers = 0;
      notifyListeners();
      return reward;
    }
    return 0;
  }

  void nextRadioChannel() {
    _radioChannel = (_radioChannel + 1) % 3;
    if (!_isMuted) {
      AudioSynth.playGameplayMusic(_radioChannel);
    }
    notifyListeners();
  }

  void collectNearMissBonus() {
    _danfoCoins += 3;
    ScoreService.saveCoins(_danfoCoins);
    AudioSynth.playCoin();
    notifyListeners();
  }

  bool buyVehicle(String vehicleId, int cost) {
    if (_unlockedVehicles.contains(vehicleId)) return false;
    if (_danfoCoins >= cost) {
      _danfoCoins -= cost;
      _unlockedVehicles.add(vehicleId);
      ScoreService.saveCoins(_danfoCoins);
      ScoreService.saveUnlockedVehicles(_unlockedVehicles);
      AudioSynth.speak("Correct! See your new ride! Motor don set!");
      notifyListeners();
      return true;
    }
    return false;
  }

  void selectVehicle(String vehicleId) {
    if (_unlockedVehicles.contains(vehicleId)) {
      _selectedVehicle = vehicleId;
      ScoreService.saveSelectedVehicle(vehicleId);
      notifyListeners();
    }
  }

  void activateMagnet(double duration) {
    _magnetTimeLeft = duration;
    notifyListeners();
  }

  void activateEscort(double duration) {
    _escortTimeLeft = duration;
    notifyListeners();
  }

  void tickPowerUps(double dt) {
    bool changed = false;
    if (_magnetTimeLeft > 0.0) {
      _magnetTimeLeft = (_magnetTimeLeft - dt).clamp(0.0, double.infinity);
      changed = true;
    }
    if (_escortTimeLeft > 0.0) {
      _escortTimeLeft = (_escortTimeLeft - dt).clamp(0.0, double.infinity);
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }
}

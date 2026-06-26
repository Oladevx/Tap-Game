import 'dart:math';
import 'package:audioplayers/audioplayers.dart';

class AudioSynth {
  static final AudioPlayer _voicePlayer = AudioPlayer();
  static final AudioPlayer _musicPlayer = AudioPlayer();
  static final Random _random = Random();
  static bool isMuted = false;

  static void init() {
    // Native initialization (if any)
  }

  static void setMuted(bool mute) {
    isMuted = mute;
    try {
      if (mute) {
        _musicPlayer.setVolume(0.0);
        _voicePlayer.setVolume(0.0);
        _voicePlayer.stop();
      } else {
        _musicPlayer.setVolume(0.4);
        _voicePlayer.setVolume(1.0);
      }
    } catch (_) {
      // Catch platform channel errors in unit tests
    }
  }

  static void playJump() {
    if (isMuted) return;
  }

  static void playDoubleJump() {
    if (isMuted) return;
  }

  static void playLand() {
    if (isMuted) return;
  }

  static void playCrash() {
    if (isMuted) return;
  }

  static void playMilestone() {
    if (isMuted) return;
  }

  static void playCoin() {
    if (isMuted) return;
  }

  static void speak(String text) async {
    if (isMuted) return;
    String? key;
    final lower = text.toLowerCase();

    if (lower.contains('wole') || lower.contains('sharpaly') || lower.contains('change dey')) {
      key = 'welcome';
    } else if (lower.contains('waste my time') || lower.contains('wan try again') || lower.contains('enter enter')) {
      key = 'try_again';
    } else if (lower.contains('jam') || lower.contains('chineke') || lower.contains('comot') || lower.contains('scatter')) {
      key = _random.nextBool() ? 'crash' : 'game_over_female';
    } else if (lower.contains('oga driver') || lower.contains('dey try')) {
      key = 'milestone_500';
    } else if (lower.contains('e don do') || lower.contains('you too much') || lower.contains('keep am going')) {
      key = 'milestone_250';
    } else if (lower.contains('legend') || lower.contains('no shaking')) {
      key = 'milestone_1000';
    } else if (lower.contains('fresh') || lower.contains('na levels') || lower.contains('moto don')) {
      key = 'upgrade';
    } else if (lower.contains('ibadan') || lower.contains('oyo state')) {
      key = 'city_ibadan';
    } else if (lower.contains('benin') || lower.contains('drop your load')) {
      key = 'city_benin';
    } else if (lower.contains('enugu') || lower.contains('coal city')) {
      key = 'city_enugu';
    } else if (lower.contains('calabar') || lower.contains('clean city')) {
      key = 'city_calabar';
    } else if (lower.contains('ph city') || lower.contains('shine your eye') || lower.contains('port harcourt')) {
      key = 'city_ph';
    } else if (lower.contains('lokoja') || lower.contains('confluence')) {
      key = 'city_lokoja';
    } else if (lower.contains('abuja') || lower.contains('capital city')) {
      key = 'city_abuja';
    } else if (lower.contains('kaduna') || lower.contains('crocodile')) {
      key = 'city_kaduna';
    } else if (lower.contains('kano') || lower.contains('sannu da zuwa')) {
      key = 'city_kano';
    } else if (lower.contains('zaria')) {
      key = 'city_zaria';
    } else if (lower.contains('katsina')) {
      key = 'city_katsina';
    } else if (lower.contains('sokoto')) {
      key = 'city_sokoto';
    } else if (lower.contains('cotonou')) {
      key = 'city_cotonou';
    } else if (lower.contains('accra')) {
      key = 'city_accra';
    } else if (lower.contains('london') || lower.contains('mind the gap')) {
      key = 'city_london';
    } else if (lower.contains('mars') || lower.contains('rocket don land')) {
      key = 'city_mars';
    } else if (lower.contains('drop money') || lower.contains('agbero') || lower.contains('oya drop')) {
      key = 'agbero';
    } else if (lower.contains('wait small') || lower.contains('check change') || lower.contains('park make')) {
      key = 'pause';
    } else if (lower.contains('boost') || lower.contains('jet speed') || lower.contains('looking back')) {
      key = 'turbo_start';
    }

    if (key != null) {
      try {
        await _voicePlayer.stop();
        await _voicePlayer.play(AssetSource('audio/$key.mp3'));
      } catch (e) {
        print("Error playing native voice clip: $e");
      }
    }
  }

  static void playMenuMusic() async {
    try {
      await _musicPlayer.stop();
      _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.setVolume(isMuted ? 0.0 : 0.4);
      await _musicPlayer.play(AssetSource('audio/menu_music.wav'));
    } catch (e) {
      print("Error playing native menu music: $e");
    }
  }

  static void playGameplayMusic([int channel = 0]) async {
    try {
      await _musicPlayer.stop();
      _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.setVolume(isMuted ? 0.0 : 0.45);
      String track = 'game_music.wav';
      if (channel == 1) {
        track = 'fuji_music.wav';
      } else if (channel == 2) {
        track = 'chill_music.wav';
      }
      await _musicPlayer.play(AssetSource('audio/$track'));
    } catch (e) {
      print("Error playing native game music: $e");
    }
  }

  static void stopMusic() async {
    try {
      await _musicPlayer.stop();
    } catch (e) {}
  }
}

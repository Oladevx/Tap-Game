import 'dart:async';
import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'game/tap_escape_game.dart';
import 'providers/game_state_notifier.dart';
import 'services/audio_synth.dart';
import 'screens/home_screen.dart';
import 'screens/game_over_overlay.dart';

void main() {
  // Wrap entire app in a zone to catch ALL uncaught errors
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Global Flutter error handler
    FlutterError.onError = (details) {
      debugPrint('FlutterError: ${details.exception}');
    };

    // Force Landscape Orientation Only
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // Set immersive sticky full-screen mode for the game
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    runApp(const TapEscapeApp());
  }, (error, stack) {
    debugPrint('Uncaught error: $error');
    debugPrint('$stack');
  });
}

class TapEscapeApp extends StatefulWidget {
  const TapEscapeApp({super.key});

  @override
  State<TapEscapeApp> createState() => _TapEscapeAppState();
}

class _TapEscapeAppState extends State<TapEscapeApp> {
  late final GameStateNotifier _gameStateNotifier;
  late final TapEscapeGame _game;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _gameStateNotifier = GameStateNotifier();
    _gameStateNotifier.initialize();
    _game = TapEscapeGame(stateNotifier: _gameStateNotifier);
    AudioSynth.playMenuMusic(); // Start menu music
  }

  @override
  void dispose() {
    _gameStateNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tap Escape',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFD700), // Accent Yellow theme
          brightness: Brightness.dark,
        ),
      ),
      home: Scaffold(
        body: ListenableBuilder(
          listenable: _gameStateNotifier,
          builder: (context, _) {
            // Render the home screen if the user is not actively playing
            if (!_isPlaying) {
              return HomeScreen(
                bestScore: _gameStateNotifier.bestScore,
                stateNotifier: _gameStateNotifier,
                onPlayPressed: () {
                  setState(() {
                    _isPlaying = true;
                  });
                  _game.resetGame();
                  AudioSynth.playGameplayMusic(_gameStateNotifier.radioChannel); // Start gameplay music
                  AudioSynth.speak("Oya! Oya oya oya! Wole wole, sharpaly! Your change dey your hand oh!");
                },
              );
            }

            return Stack(
              children: [
                // Flame Game Widget layer
                Positioned.fill(
                  child: GameWidget<TapEscapeGame>(
                    game: _game,
                    loadingBuilder: (context) => const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFFFD700),
                      ),
                    ),
                  ),
                ),

                // HUD displays (during active gameplay)
                if (!_gameStateNotifier.isGameOver) ...[
                  // Top Left: Pause + Coins + Passengers
                  Positioned(
                    top: 24,
                    left: 24,
                    right: 24,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left Column: Pause button and HUD stats
                        Row(
                          children: [
                            SizedBox(
                              width: 48,
                              height: 48,
                              child: IconButton(
                                onPressed: () {
                                  _gameStateNotifier.togglePause();
                                },
                                icon: Icon(
                                  _gameStateNotifier.isPaused ? Icons.play_arrow : Icons.pause,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black.withOpacity(0.5),
                                  shape: const CircleBorder(),
                                  side: const BorderSide(color: Color(0xFFFFD700), width: 1.5),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Coins Display
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.6), width: 1.5),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.monetization_on, color: Color(0xFFFFD700), size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${_gameStateNotifier.danfoCoins}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Passengers Display
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.cyanAccent.withOpacity(0.6), width: 1.5),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.people, color: Colors.cyanAccent, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    'PASSENGERS: ${_gameStateNotifier.passengers}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                ],

                // Render the score milestone toast overlay when active
                if (_gameStateNotifier.activeMilestoneText != null)
                  Positioned(
                    top: 24,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFFFD700),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFD700).withOpacity(0.2),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Text(
                          _gameStateNotifier.activeMilestoneText!,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFFD700),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ).animate()
                       .slideY(begin: -1.0, end: 0.0, duration: 300.ms, curve: Curves.easeOutBack)
                       .then(delay: 900.ms)
                       .fadeOut(duration: 300.ms),
                    ),
                  ),

                // Premium Game Over Modal Screen Overlay
                if (_gameStateNotifier.isGameOver)
                  Positioned.fill(
                    child: GameOverOverlay(
                      score: _gameStateNotifier.score,
                      bestScore: _gameStateNotifier.bestScore,
                      onTryAgainPressed: () {
                        _game.resetGame();
                        AudioSynth.playGameplayMusic(_gameStateNotifier.radioChannel); // Restart gameplay music
                        AudioSynth.speak("Ah ah! You wan try again? Oya! Enter enter! No waste my time oh!");
                      },
                      onHomePressed: () {
                        setState(() {
                          _isPlaying = false;
                        });
                        _game.resetGame();
                        AudioSynth.playMenuMusic(); // Return to menu music
                      },
                    ),
                  ),

                // Pause Menu Backdrop & Card Overlay
                if (_gameStateNotifier.isPaused)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withOpacity(0.6),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Center(
                          child: Container(
                            width: 320,
                            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                            decoration: BoxDecoration(
                              color: const Color(0xFF141414),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFFFD700).withOpacity(0.4),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFD700).withOpacity(0.1),
                                  blurRadius: 30,
                                  spreadRadius: 2,
                                )
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'GAME PAUSED',
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFFFD700),
                                    letterSpacing: 2.0,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'HOLD ON! PARK MAKE I CHECK CHANGE!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white60,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  onPressed: () {
                                    _gameStateNotifier.togglePause();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFD700),
                                    foregroundColor: Colors.black,
                                    minimumSize: const Size(double.infinity, 44),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    elevation: 3,
                                  ),
                                  child: const Text('RESUME GAME', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton(
                                  onPressed: () {
                                    _gameStateNotifier.togglePause(); // resume first
                                    _game.resetGame(); // then restart
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFFFD700),
                                    side: const BorderSide(color: Color(0xFFFFD700), width: 1.5),
                                    minimumSize: const Size(double.infinity, 44),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: const Text('RESTART', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                                ),
                                const SizedBox(height: 10),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _isPlaying = false;
                                    });
                                    _game.resetGame();
                                    AudioSynth.playMenuMusic(); // Return to menu music
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white54,
                                    minimumSize: const Size(double.infinity, 36),
                                  ),
                                  child: const Text('EXIT TO HOME', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

import 'dart:math';
import 'package:flutter/material.dart';
import '../providers/game_state_notifier.dart';
import '../services/audio_synth.dart';

class HomeScreen extends StatefulWidget {
  final int bestScore;
  final GameStateNotifier stateNotifier;
  final VoidCallback onPlayPressed;

  const HomeScreen({
    super.key,
    required this.bestScore,
    required this.stateNotifier,
    required this.onPlayPressed,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<Map<String, dynamic>> _citiesList = [
    {'id': 'lagos', 'name': 'Lagos', 'milestone': 0, 'call': 'Lagos! Lagos! Wole wole wole, wole sharpaly! Enter with your change dey go!'},
    {'id': 'ibadan', 'name': 'Ibadan', 'milestone': 200, 'call': 'Ibadan! Ibadan straight! Enter with your change oh!'},
    {'id': 'benin', 'name': 'Benin', 'milestone': 500, 'call': 'Benin! Benin, drop your load, make we go!'},
    {'id': 'enugu', 'name': 'Enugu', 'milestone': 900, 'call': 'Enugu, Coal City! No block road!'},
    {'id': 'calabar', 'name': 'Calabar', 'milestone': 1200, 'call': 'Calabar Canaan! Clean city, no throw dirt!'},
    {'id': 'ph', 'name': 'PH City', 'milestone': 1600, 'call': 'P H City! Shine your eye for here!'},
    {'id': 'lokoja', 'name': 'Lokoja', 'milestone': 2000, 'call': 'Lokoja confluence! Stop for fish and water!'},
    {'id': 'abuja', 'name': 'Abuja', 'milestone': 2400, 'call': 'Abuja! Capital City! Hold your seatbelt!'},
    {'id': 'kaduna', 'name': 'Kaduna', 'milestone': 2800, 'call': 'Kaduna! Crocodile city, enter with your change!'},
    {'id': 'kano', 'name': 'Kano', 'milestone': 3200, 'call': 'Kano! Sannu da zuwa! Sannu da zuwa!'},
    {'id': 'zaria', 'name': 'Zaria', 'milestone': 3600, 'call': 'Zaria city! Center of learning, buy groundnut and rest!'},
    {'id': 'katsina', 'name': 'Katsina', 'milestone': 4000, 'call': 'Katsina! Home of hospitality, feel at home!'},
    {'id': 'sokoto', 'name': 'Sokoto', 'milestone': 4500, 'call': 'Sokoto! Seat of Caliphate, peace and blessings!'},
    {'id': 'cotonou', 'name': 'Cotonou', 'milestone': 5000, 'call': 'Cotonou border! Park make I check change!'},
    {'id': 'lome', 'name': 'Lomé', 'milestone': 5500, 'call': 'Lome Togo! Welcome to Togo, hold your passport!'},
    {'id': 'accra', 'name': 'Accra', 'milestone': 6000, 'call': 'Accra Ghana! Gateway to West Africa!'},
    {'id': 'abidjan', 'name': 'Abidjan', 'milestone': 7000, 'call': 'Abidjan Cote d\'Ivoire! Final bus stop, everybody drop!'},
  ];

  Color _getNodeColor(String cityId, int milestone) {
    final unlocked = widget.stateNotifier.unlockedCities;
    if (unlocked.contains(cityId)) {
      final idx = _citiesList.indexWhere((c) => c['id'] == cityId);
      final nextIdx = idx + 1;
      if (nextIdx < _citiesList.length) {
        final nextCity = _citiesList[nextIdx]['id'];
        if (!unlocked.contains(nextCity)) {
          return const Color(0xFFFFD700); // Furthest unlocked is active (Yellow)
        }
      } else {
        return const Color(0xFFFFD700);
      }
      return const Color(0xFF2E7D32); // Unlocked (Green)
    }
    return const Color(0xFFC62828); // Locked (Red)
  }

  void _onCityTap(Map<String, dynamic> city) {
    // Disabled to prevent unwanted voice triggers on tapping timeline nodes
  }

  Widget _buildDirectModeCard({
    required BuildContext context,
    required String modeId,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String difficulty,
    required Color difficultyColor,
    required double cardWidth,
    required double cardHeight,
    required bool isCompact,
  }) {
    return GestureDetector(
      onTap: () {
        widget.stateNotifier.setGameMode(modeId);
        widget.onPlayPressed();
      },
      child: Container(
        width: cardWidth,
        height: cardHeight,
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 10 : 14,
          vertical: isCompact ? 5 : 12,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.15),
              Colors.black.withOpacity(0.4),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.4),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: isCompact ? 18 : 22),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: difficultyColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: difficultyColor, width: 0.8),
                  ),
                  child: Text(
                    difficulty,
                    style: TextStyle(
                      fontSize: isCompact ? 7 : 8,
                      fontWeight: FontWeight.w900,
                      color: difficultyColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isCompact ? 10 : 12,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 0.6,
              ),
            ),
            if (!isCompact) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white54,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showModeSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0D0D0D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF0D0D0D),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: const Color(0xFFFFD700).withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'SELECT CHALLENGE MODE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFFD700),
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pick your route and start driving!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildModeCard(
                        context: context,
                        modeId: 'lagos_city',
                        title: 'LAGOS CITY RUN',
                        subtitle: 'Lagos → Sokoto (Full Nigeria Highway)',
                        description: 'Start from Lagos and drive through every state in Nigeria. Classic ground-based gameplay with all obstacles.',
                        icon: Icons.directions_bus,
                        color: const Color(0xFFF2A900),
                        difficulty: 'EASY',
                        difficultyColor: const Color(0xFF4CAF50),
                      ),
                      const SizedBox(height: 12),
                      _buildModeCard(
                        context: context,
                        modeId: 'west_africa',
                        title: 'WEST AFRICA CHALLENGE',
                        subtitle: 'Sokoto → Cotonou → Accra',
                        description: 'Start at Sokoto and cross the border into Cotonou and Accra. Faster speeds, more Agberos at the border!',
                        icon: Icons.public,
                        color: const Color(0xFF2196F3),
                        difficulty: 'MEDIUM',
                        difficultyColor: const Color(0xFFFFA726),
                      ),
                      const SizedBox(height: 12),
                      _buildModeCard(
                        context: context,
                        modeId: 'jet_flight',
                        title: 'JET PLANE FLIGHT',
                        subtitle: 'Accra → Ocean → London',
                        description: 'Your Danfo morphs into a Jet Plane! Fly over the Atlantic Ocean avoiding clouds and storms to reach London.',
                        icon: Icons.flight,
                        color: const Color(0xFF00BCD4),
                        difficulty: 'HARD',
                        difficultyColor: const Color(0xFFE53935),
                      ),
                      const SizedBox(height: 12),
                      _buildModeCard(
                        context: context,
                        modeId: 'space_mission',
                        title: 'MARS SPACE MISSION',
                        subtitle: 'London → Space → Mars',
                        description: 'Your Danfo morphs into a Space Rocket! Navigate asteroids and satellites through deep space to reach Mars!',
                        icon: Icons.rocket_launch,
                        color: const Color(0xFF9C27B0),
                        difficulty: 'EXTREME',
                        difficultyColor: const Color(0xFFD50000),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModeCard({
    required BuildContext context,
    required String modeId,
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Color color,
    required String difficulty,
    required Color difficultyColor,
  }) {
    return GestureDetector(
      onTap: () {
        widget.stateNotifier.setGameMode(modeId);
        Navigator.of(context).pop();
        widget.onPlayPressed();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.15),
              Colors.black.withOpacity(0.4),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color, width: 1.5),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: difficultyColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: difficultyColor, width: 1),
                        ),
                        child: Text(
                          difficulty,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: difficultyColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white54,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.play_circle_fill, color: color, size: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressTimeline() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFFD700).withOpacity(0.25),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'FEDERAL HIGHWAY ROUTE PROGRESS',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: Color(0xFFFFD700),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_citiesList.length * 2 - 1, (index) {
                if (index.isOdd) {
                  final cityIdx = (index - 1) ~/ 2;
                  final leftCity = _citiesList[cityIdx]['id'];
                  final rightCity = _citiesList[cityIdx + 1]['id'];
                  final unlocked = widget.stateNotifier.unlockedCities;
                  final isPassed = unlocked.contains(leftCity) && unlocked.contains(rightCity);

                  return Container(
                    width: 24,
                    height: 2,
                    color: isPassed ? const Color(0xFF2E7D32) : Colors.white24,
                  );
                } else {
                  final cityIdx = index ~/ 2;
                  final city = _citiesList[cityIdx];
                  final nodeColor = _getNodeColor(city['id'], city['milestone'] as int);
                  final isUnlocked = widget.stateNotifier.unlockedCities.contains(city['id']);

                  return GestureDetector(
                    onTap: () => _onCityTap(city),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: nodeColor,
                              shape: BoxShape.circle,
                              boxShadow: isUnlocked
                                  ? [
                                      BoxShadow(
                                        color: nodeColor.withOpacity(0.5),
                                        blurRadius: 5,
                                        spreadRadius: 0.5,
                                      )
                                    ]
                                  : null,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                            ),
                            child: isUnlocked
                                ? const Center(
                                    child: Icon(
                                      Icons.check,
                                      size: 8,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            city['name'] as String,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: isUnlocked ? Colors.white : Colors.white30,
                            ),
                          ),
                          Text(
                            '${city['milestone']} km',
                            style: TextStyle(
                              fontSize: 8,
                              color: isUnlocked ? const Color(0xFFFFD700).withOpacity(0.7) : Colors.white12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              }),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isCompact = screenSize.height < 450;
    final titleSize = isCompact ? 28.0 : 48.0;
    final padV = isCompact ? 12.0 : 32.0;
    final padH = isCompact ? 16.0 : 24.0;
    final btnHeight = isCompact ? 42.0 : 56.0;
    final btnWidth = isCompact ? 150.0 : 190.0;
    final garageSize = isCompact ? 42.0 : 56.0;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: SkylinePainter(),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
                child: isCompact
                    ? _buildCompactLayout(titleSize, btnHeight, btnWidth, garageSize)
                    : _buildFullLayout(titleSize, btnHeight, btnWidth, garageSize),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactLayout(double titleSize, double btnHeight, double btnWidth, double garageSize) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'TAP ESCAPE',
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.w900,
                letterSpacing: 3.0,
                color: const Color(0xFFFFD700),
                shadows: [
                  Shadow(
                    color: const Color(0xFFFFD700).withOpacity(0.5),
                    blurRadius: 16,
                  ),
                  Shadow(
                    color: Colors.black.withOpacity(0.8),
                    offset: const Offset(2, 2),
                    blurRadius: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFFFD700).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.emoji_events, color: Color(0xFFFFD700), size: 14),
                      const SizedBox(width: 6),
                      Text(
                        'BEST: ${widget.bestScore}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Radio Station Selector
                ListenableBuilder(
                  listenable: widget.stateNotifier,
                  builder: (context, _) {
                    final isMuted = widget.stateNotifier.isMuted;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFFFD700).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.radio, color: Color(0xFFFFD700), size: 14),
                          const SizedBox(width: 6),
                          Text(
                            isMuted
                                ? 'MUTED'
                                : widget.stateNotifier.radioChannel == 0
                                    ? 'AFRO-FUSION'
                                    : widget.stateNotifier.radioChannel == 1
                                        ? 'FUJI HEAT'
                                        : 'CHILL HIGHLIFE',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.skip_next, color: Color(0xFFFFD700), size: 16),
                            onPressed: isMuted
                                ? null
                                : widget.stateNotifier.nextRadioChannel,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                ListenableBuilder(
                  listenable: widget.stateNotifier,
                  builder: (context, _) {
                    final isMuted = widget.stateNotifier.isMuted;
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFFD700).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          isMuted ? Icons.volume_off : Icons.volume_up,
                          color: const Color(0xFFFFD700),
                          size: 16,
                        ),
                        onPressed: widget.stateNotifier.toggleMute,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                widget.stateNotifier.setGameMode('lagos_city');
                widget.onPlayPressed();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                minimumSize: Size(btnWidth, btnHeight),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                elevation: 8,
                shadowColor: const Color(0xFFFFD700).withOpacity(0.4),
              ),
              child: const Text(
                'START RUN',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: () => _openGarage(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1E1E),
                foregroundColor: const Color(0xFFFFD700),
                elevation: 8,
                side: const BorderSide(color: Color(0xFFFFD700), width: 1.5),
                minimumSize: Size(garageSize, garageSize),
                shape: const CircleBorder(),
              ),
              child: const Icon(Icons.airport_shuttle, size: 18),
            ),
          ],
        ),

        _buildProgressTimeline(),

        Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.75),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
          ),
          child: const Text(
            'Tap to jump  •  Double tap to fly  •  Don\'t touch anything',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white60),
          ),
        ),
      ],
    );
  }

  Widget _buildFullLayout(double titleSize, double btnHeight, double btnWidth, double garageSize) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          children: [
            const SizedBox(height: 10),
            Text(
              'TAP ESCAPE',
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.w900,
                letterSpacing: 4.0,
                color: const Color(0xFFFFD700),
                shadows: [
                  Shadow(
                    color: const Color(0xFFFFD700).withOpacity(0.5),
                    blurRadius: 20,
                  ),
                  Shadow(
                    color: Colors.black.withOpacity(0.8),
                    offset: const Offset(3, 3),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFFD700).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.emoji_events, color: Color(0xFFFFD700), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'BEST RECORD: ${widget.bestScore}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Radio Station Selector
                ListenableBuilder(
                  listenable: widget.stateNotifier,
                  builder: (context, _) {
                    final isMuted = widget.stateNotifier.isMuted;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFFFD700).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.radio, color: Color(0xFFFFD700), size: 16),
                          const SizedBox(width: 8),
                          Text(
                            isMuted
                                ? 'RADIO: MUTED'
                                : widget.stateNotifier.radioChannel == 0
                                    ? 'AFRO-FUSION'
                                    : widget.stateNotifier.radioChannel == 1
                                        ? 'FUJI HEAT'
                                        : 'CHILL HIGHLIFE',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.skip_next, color: Color(0xFFFFD700), size: 16),
                            onPressed: isMuted
                                ? null
                                : widget.stateNotifier.nextRadioChannel,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 12),
                ListenableBuilder(
                  listenable: widget.stateNotifier,
                  builder: (context, _) {
                    final isMuted = widget.stateNotifier.isMuted;
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFFD700).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        icon: Icon(
                          isMuted ? Icons.volume_off : Icons.volume_up,
                          color: const Color(0xFFFFD700),
                          size: 20,
                        ),
                        onPressed: widget.stateNotifier.toggleMute,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        Column(
          children: [
            ElevatedButton(
              onPressed: () {
                widget.stateNotifier.setGameMode('lagos_city');
                widget.onPlayPressed();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                minimumSize: Size(btnWidth, btnHeight),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                elevation: 8,
                shadowColor: const Color(0xFFFFD700).withOpacity(0.4),
              ),
              child: const Text(
                'START RUN',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _openGarage(context),
              icon: const Icon(Icons.airport_shuttle, size: 20),
              label: const Text(
                'GARAGE & UPGRADES',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1E1E),
                foregroundColor: const Color(0xFFFFD700),
                elevation: 6,
                side: const BorderSide(color: Color(0xFFFFD700), width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),

        _buildProgressTimeline(),

        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.75),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'HOW TO PLAY',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFFFFD700), letterSpacing: 1.5),
              ),
              SizedBox(height: 8),
              Text(
                'Tap to jump. Double tap to fly. Don\'t touch anything.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white70, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openGarage(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121212),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ListenableBuilder(
          listenable: widget.stateNotifier,
          builder: (context, _) {
            final notifier = widget.stateNotifier;
            final screenSize = MediaQuery.of(context).size;
            final sheetHeight = screenSize.height * 0.9;
            return Container(
              height: sheetHeight,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(
                  color: const Color(0xFFFFD700).withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Pull bar indicator
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.airport_shuttle, color: Color(0xFFFFD700), size: 28),
                          SizedBox(width: 12),
                          Text(
                            'DANFO GARAGE',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFD700),
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFFD700), width: 1),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.monetization_on, color: Color(0xFFFFD700), size: 16),
                            const SizedBox(width: 6),
                            Text(
                              '${notifier.danfoCoins} COINS',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFD700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildUpgradeRow(
                            title: 'Engine Tuning',
                            description: 'Increases jump power by 6% per level.',
                            level: notifier.engineLevel,
                            maxLevel: 5,
                            cost: notifier.getUpgradeCost(notifier.engineLevel),
                            onBuy: () => notifier.buyUpgrade('engine'),
                            canBuy: notifier.danfoCoins >= notifier.getUpgradeCost(notifier.engineLevel) && notifier.engineLevel < 5,
                          ),
                          const Divider(color: Colors.white12, height: 16),
                          _buildUpgradeRow(
                            title: 'Tire Thread',
                            description: 'Multiplies score gain rate by 12% per level.',
                            level: notifier.tireLevel,
                            maxLevel: 5,
                            cost: notifier.getUpgradeCost(notifier.tireLevel),
                            onBuy: () => notifier.buyUpgrade('tire'),
                            canBuy: notifier.danfoCoins >= notifier.getUpgradeCost(notifier.tireLevel) && notifier.tireLevel < 5,
                          ),
                          const Divider(color: Colors.white12, height: 16),
                          _buildUpgradeRow(
                            title: 'Chassis Armor (Shield)',
                            description: 'Absorbs one crash. Visual neon shield.',
                            level: notifier.shieldLevel,
                            maxLevel: 1,
                            cost: 40,
                            onBuy: () => notifier.buyUpgrade('shield'),
                            canBuy: notifier.danfoCoins >= 40 && notifier.shieldLevel < 1,
                          ),
                           const Divider(color: Colors.white12, height: 24),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'SELECT PLAYABLE RIDE',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFD700),
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildVehicleCard(
                            notifier: notifier,
                            id: 'danfo',
                            name: 'Classic Danfo Bus',
                            description: 'Lagos standard commercial bus. Balanced physics.',
                            cost: 0,
                            icon: Icons.directions_bus,
                            color: const Color(0xFFF2A900),
                          ),
                          const SizedBox(height: 12),
                          _buildVehicleCard(
                            notifier: notifier,
                            id: 'okada',
                            name: 'Okada Motorcycle',
                            description: 'Speedy bunny-hop double jumps, faster descent gravity.',
                            cost: 120,
                            icon: Icons.motorcycle,
                            color: const Color(0xFFE53935),
                          ),
                          const SizedBox(height: 12),
                          _buildVehicleCard(
                            notifier: notifier,
                            id: 'keke',
                            name: 'Keke Napep Tricycle',
                            description: 'Wobbly ground suspension, lower jump gravity.',
                            cost: 200,
                            icon: Icons.two_wheeler,
                            color: const Color(0xFFFFD700),
                          ),
                          const SizedBox(height: 12),
                          _buildVehicleCard(
                            notifier: notifier,
                            id: 'bicycle',
                            name: 'Delivery Bicycle',
                            description: 'Brings high score multiplier (+50%), manual pedal speed.',
                            cost: 300,
                            icon: Icons.pedal_bike,
                            color: const Color(0xFF4CAF50),
                          ),
                          const Divider(color: Colors.white12, height: 24),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'CUSTOM VEHICLE SKINS',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFD700),
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildSkinCard(
                            notifier: notifier,
                            id: 'yellow',
                            name: 'Yellow Classic',
                            description: 'Lagos signature yellow Danfo bus.',
                            cost: 0,
                            color: const Color(0xFFF2A900),
                          ),
                          const SizedBox(height: 12),
                          _buildSkinCard(
                            notifier: notifier,
                            id: 'red',
                            name: 'Red Racer',
                            description: 'Sporty red body with speed stripes.',
                            cost: 100,
                            color: const Color(0xFFE53935),
                          ),
                          const SizedBox(height: 12),
                          _buildSkinCard(
                            notifier: notifier,
                            id: 'blue',
                            name: 'Blue Luxury Big Bus',
                            description: 'Double-decker design for VIP travel.',
                            cost: 250,
                            color: const Color(0xFF0D47A1),
                          ),
                          const SizedBox(height: 12),
                          _buildSkinCard(
                            notifier: notifier,
                            id: 'green',
                            name: 'Green Express',
                            description: 'Premium emerald green fast courier style.',
                            cost: 400,
                            color: const Color(0xFF1B5E20),
                          ),
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                notifier.resetUpgrades();
                              },
                              child: Text(
                                'RESET GARAGE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildVehicleCard({
    required GameStateNotifier notifier,
    required String id,
    required String name,
    required String description,
    required int cost,
    required IconData icon,
    required Color color,
  }) {
    final isUnlocked = notifier.unlockedVehicles.contains(id);
    final isSelected = notifier.selectedVehicle == id;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSelected 
            ? color.withOpacity(0.15) 
            : Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected 
              ? color 
              : (isUnlocked ? Colors.white24 : Colors.white10),
          width: isSelected ? 2.0 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white30, width: 1),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 6,
                  spreadRadius: 1,
                )
              ],
            ),
            child: Icon(
              icon,
              color: id == 'keke' || id == 'danfo' ? Colors.black : Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (isSelected)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'SELECTED',
                style: TextStyle(
                  color: id == 'keke' || id == 'danfo' ? Colors.black : Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            )
          else if (isUnlocked)
            ElevatedButton(
              onPressed: () => notifier.selectVehicle(id),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1E1E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.white24, width: 1),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                minimumSize: Size.zero,
              ),
              child: const Text(
                'SELECT',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            )
          else
            ElevatedButton(
              onPressed: notifier.danfoCoins >= cost 
                  ? () => notifier.buyVehicle(id, cost) 
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                disabledBackgroundColor: Colors.white10,
                disabledForegroundColor: Colors.white24,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                minimumSize: Size.zero,
              ),
              child: Text(
                'BUY ($cost)',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSkinCard({
    required GameStateNotifier notifier,
    required String id,
    required String name,
    required String description,
    required int cost,
    required Color color,
  }) {
    final isUnlocked = notifier.unlockedSkins.contains(id);
    final isSelected = notifier.selectedSkin == id;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSelected 
            ? color.withOpacity(0.15) 
            : Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected 
              ? color 
              : (isUnlocked ? Colors.white24 : Colors.white10),
          width: isSelected ? 2.0 : 1.0,
        ),
      ),
      child: Row(
        children: [
          // Vehicle Color Indicator Box
          Container(
            width: 48,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white30, width: 1),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 6,
                  spreadRadius: 1,
                )
              ],
            ),
            child: Center(
              child: Text(
                id == 'blue' ? '2D' : '1D',
                style: TextStyle(
                  color: id == 'yellow' ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Skin details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Action button
          if (isSelected)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'EQUIPPED',
                style: TextStyle(
                  color: id == 'yellow' ? Colors.black : Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            )
          else if (isUnlocked)
            ElevatedButton(
              onPressed: () => notifier.selectSkin(id),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1E1E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.white24, width: 1),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                minimumSize: Size.zero,
              ),
              child: const Text(
                'EQUIP',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            )
          else
            ElevatedButton(
              onPressed: notifier.danfoCoins >= cost 
                  ? () => notifier.buySkin(id, cost) 
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                disabledBackgroundColor: Colors.white10,
                disabledForegroundColor: Colors.white24,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                minimumSize: Size.zero,
              ),
              child: Text(
                'BUY ($cost)',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUpgradeRow({
    required String title,
    required String description,
    required int level,
    required int maxLevel,
    required int cost,
    required VoidCallback onBuy,
    required bool canBuy,
  }) {
    final isMax = level >= maxLevel;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: List.generate(
                      maxLevel,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        width: 10,
                        height: 6,
                        decoration: BoxDecoration(
                          color: index < level ? const Color(0xFFFFD700) : Colors.white12,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: canBuy ? onBuy : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFD700),
            foregroundColor: Colors.black,
            disabledBackgroundColor: Colors.white10,
            disabledForegroundColor: Colors.white30,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            isMax
                ? 'MAX'
                : 'BUY ($cost)',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class SkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Night sky background gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0D0D0D),
          Color(0xFF1E1005), // Sunset/night orange-brown hint
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Stars Paint
    final starsPaint = Paint()..color = Colors.white.withOpacity(0.3);
    final random = Random(42); // Seeded so it doesn't flicker
    for (int i = 0; i < 40; i++) {
      final sx = random.nextDouble() * size.width;
      final sy = random.nextDouble() * size.height * 0.55;
      final radius = random.nextDouble() * 1.5;
      canvas.drawCircle(Offset(sx, sy), radius, starsPaint);
    }

    // Moon Glow
    final moonPaint = Paint()
      ..color = const Color(0xFFFFD700).withOpacity(0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.2), 40, moonPaint);

    // Moon Solid
    final moonSolidPaint = Paint()..color = const Color(0xFFFFD700).withOpacity(0.85);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.2), 22, moonSolidPaint);

    final shadowPaint = Paint()..color = const Color(0xFF070707);
    final buildingPaint = Paint()..color = const Color(0xFF020202);

    // Draw background buildings (slightly lighter/shadowed)
    final backPath = Path();
    backPath.moveTo(0, size.height);
    List<Offset> backBuildings = [
      Offset(size.width * 0.05, size.height * 0.65),
      Offset(size.width * 0.15, size.height * 0.65),
      Offset(size.width * 0.15, size.height),
      
      Offset(size.width * 0.22, size.height * 0.55),
      Offset(size.width * 0.32, size.height * 0.55),
      Offset(size.width * 0.32, size.height),

      Offset(size.width * 0.45, size.height * 0.7),
      Offset(size.width * 0.52, size.height * 0.7),
      Offset(size.width * 0.52, size.height),

      Offset(size.width * 0.60, size.height * 0.6),
      Offset(size.width * 0.70, size.height * 0.6),
      Offset(size.width * 0.70, size.height),

      Offset(size.width * 0.78, size.height * 0.65),
      Offset(size.width * 0.88, size.height * 0.65),
      Offset(size.width * 0.88, size.height),
    ];
    for (var p in backBuildings) {
      backPath.lineTo(p.dx, p.dy);
    }
    backPath.lineTo(size.width, size.height);
    backPath.close();
    canvas.drawPath(backPath, shadowPaint);

    // Draw foreground buildings (darkest)
    final forePath = Path();
    forePath.moveTo(0, size.height);
    List<Offset> foreBuildings = [
      Offset(size.width * 0.08, size.height * 0.55),
      Offset(size.width * 0.18, size.height * 0.55),
      Offset(size.width * 0.18, size.height),

      Offset(size.width * 0.20, size.height * 0.75),
      Offset(size.width * 0.26, size.height * 0.75),
      Offset(size.width * 0.26, size.height),

      Offset(size.width * 0.30, size.height * 0.45), // Tall tower
      Offset(size.width * 0.40, size.height * 0.45),
      Offset(size.width * 0.40, size.height),

      Offset(size.width * 0.46, size.height * 0.62),
      Offset(size.width * 0.56, size.height * 0.62),
      Offset(size.width * 0.56, size.height),

      Offset(size.width * 0.62, size.height * 0.52),
      Offset(size.width * 0.68, size.height * 0.52),
      Offset(size.width * 0.68, size.height),

      Offset(size.width * 0.72, size.height * 0.68),
      Offset(size.width * 0.80, size.height * 0.68),
      Offset(size.width * 0.80, size.height),

      Offset(size.width * 0.84, size.height * 0.58),
      Offset(size.width * 0.92, size.height * 0.58),
      Offset(size.width * 0.92, size.height),
    ];
    for (var p in foreBuildings) {
      forePath.lineTo(p.dx, p.dy);
    }
    forePath.lineTo(size.width, size.height);
    forePath.close();
    canvas.drawPath(forePath, buildingPaint);

    // Draw glowing windows on the foreground buildings
    final windowPaint = Paint()..color = const Color(0xFFFFD700).withOpacity(0.85);
    final windowRandom = Random(12345);
    for (int b = 0; b < foreBuildings.length; b += 3) {
      if (b + 1 >= foreBuildings.length) break;
      final startX = foreBuildings[b].dx;
      final endX = foreBuildings[b + 1].dx;
      final topY = foreBuildings[b].dy;
      final width = endX - startX;
      final height = size.height - topY;

      // Draw rows and columns of windows
      final cols = (width / 12).floor();
      final rows = (height / 15).floor();
      for (int c = 1; c < cols; c++) {
        for (int r = 1; r < rows - 1; r++) {
          if (windowRandom.nextDouble() > 0.65) {
            canvas.drawRect(
              Rect.fromLTWH(
                startX + c * 12 - 1.5,
                topY + r * 15 - 2,
                3,
                4,
              ),
              windowPaint,
            );
          }
        }
      }
    }

    // Third Mainland Bridge silhouette curves
    final bridgePaint = Paint()
      ..color = const Color(0xFF0F0F0F)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    
    final bridgePath = Path();
    bridgePath.moveTo(0, size.height - 10);
    bridgePath.quadraticBezierTo(
      size.width * 0.5,
      size.height - 40,
      size.width,
      size.height - 10,
    );
    canvas.drawPath(bridgePath, bridgePaint);

    // Glowing amber lights along the bridge deck
    final lightsPaint = Paint()..color = const Color(0xFFFF9800);
    for (int i = 0; i <= 24; i++) {
      final t = i / 24.0;
      final x = (1 - t) * (1 - t) * 0 + 2 * (1 - t) * t * (size.width * 0.5) + t * t * size.width;
      final y = (1 - t) * (1 - t) * (size.height - 10) + 2 * (1 - t) * t * (size.height - 40) + t * t * (size.height - 10);
      canvas.drawCircle(Offset(x, y - 2), 2, lightsPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

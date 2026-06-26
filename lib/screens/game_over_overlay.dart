import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class GameOverOverlay extends StatelessWidget {
  final int score;
  final int bestScore;
  final VoidCallback onTryAgainPressed;
  final VoidCallback onHomePressed;

  const GameOverOverlay({
    super.key,
    required this.score,
    required this.bestScore,
    required this.onTryAgainPressed,
    required this.onHomePressed,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isCompact = size.height < 450;
    final vPad = isCompact ? 12.0 : 28.0;
    final hPad = isCompact ? 20.0 : 32.0;
    final titleSize = isCompact ? 22.0 : 32.0;
    final subSize = isCompact ? 11.0 : 13.0;
    final scoreSize = isCompact ? 18.0 : 24.0;
    final labelSize = isCompact ? 12.0 : 14.0;
    final btnHeight = isCompact ? 40.0 : 52.0;
    final gap = isCompact ? 8.0 : 14.0;
    final cardWidth = size.width < 420 ? size.width * 0.85 : 380.0;

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.6),
      body: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              width: cardWidth,
              padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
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
                  // Game Over Header
                  Text(
                    'GAME OVER',
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFEF5350),
                      letterSpacing: 3.0,
                    ),
                  ),
                  SizedBox(height: isCompact ? 2 : 6),
                  Text(
                    'DANFO CRASHED!',
                    style: TextStyle(
                      fontSize: subSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.white60,
                      letterSpacing: 1.5,
                    ),
                  ),
                  SizedBox(height: isCompact ? 10 : 20),

                  // Score Board — horizontal layout for compact
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 16 : 24,
                      vertical: isCompact ? 10 : 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.05),
                        width: 1,
                      ),
                    ),
                    child: isCompact
                        ? Row(
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('SCORE', style: TextStyle(fontSize: labelSize, fontWeight: FontWeight.bold, color: Colors.white70)),
                                    Text('$score', style: TextStyle(fontSize: scoreSize, fontWeight: FontWeight.w900, color: Colors.white)),
                                  ],
                                ),
                              ),
                              Container(width: 1, height: 28, color: Colors.white12, margin: const EdgeInsets.symmetric(horizontal: 12)),
                              Expanded(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('BEST', style: TextStyle(fontSize: labelSize, fontWeight: FontWeight.bold, color: const Color(0xFFFFD700))),
                                    Text('$bestScore', style: TextStyle(fontSize: scoreSize, fontWeight: FontWeight.w900, color: const Color(0xFFFFD700))),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('SCORE', style: TextStyle(fontSize: labelSize, fontWeight: FontWeight.bold, color: Colors.white70, letterSpacing: 1.0)),
                                  Text('$score', style: TextStyle(fontSize: scoreSize, fontWeight: FontWeight.w900, color: Colors.white)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('BEST SCORE', style: TextStyle(fontSize: labelSize, fontWeight: FontWeight.bold, color: const Color(0xFFFFD700), letterSpacing: 1.0)),
                                  Text('$bestScore', style: TextStyle(fontSize: scoreSize, fontWeight: FontWeight.w900, color: const Color(0xFFFFD700))),
                                ],
                              ),
                            ],
                          ),
                  ),
                  SizedBox(height: isCompact ? 12 : 24),

                  // Buttons — row layout for compact, column for large
                  if (isCompact)
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            height: btnHeight,
                            child: ElevatedButton(
                              onPressed: onTryAgainPressed,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFD700),
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 3,
                              ),
                              child: const Text('TRY AGAIN', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: btnHeight,
                            child: OutlinedButton(
                              onPressed: () => Share.share('I scored $score in Tap Escape! Can you beat me?'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFFFD700),
                                side: const BorderSide(color: Color(0xFFFFD700), width: 1.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.share, size: 14),
                                  SizedBox(width: 4),
                                  Text('SHARE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: btnHeight,
                          width: btnHeight,
                          child: IconButton(
                            onPressed: onHomePressed,
                            icon: const Icon(Icons.home, color: Colors.white54, size: 22),
                            style: IconButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(color: Colors.white24),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    // Full-size column layout
                    ElevatedButton(
                      onPressed: onTryAgainPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD700),
                        foregroundColor: Colors.black,
                        minimumSize: Size(double.infinity, btnHeight),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 3,
                      ),
                      child: const Text('TRY AGAIN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                    ),
                    SizedBox(height: gap),
                    OutlinedButton(
                      onPressed: () => Share.share('I scored $score in Tap Escape! Can you beat me?'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFFD700),
                        side: const BorderSide(color: Color(0xFFFFD700), width: 1.5),
                        minimumSize: Size(double.infinity, btnHeight - 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.share, size: 18),
                          SizedBox(width: 8),
                          Text('SHARE SCORE', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                        ],
                      ),
                    ),
                    SizedBox(height: gap),
                    TextButton(
                      onPressed: onHomePressed,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white54,
                        minimumSize: Size(double.infinity, btnHeight - 8),
                      ),
                      child: const Text('EXIT TO HOME', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

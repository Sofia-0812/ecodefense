import 'package:flutter/material.dart';
import 'dart:async';
import 'package:ecodefense/game/ecodefense.dart';
import 'package:ecodefense/game/components/quiz_menu.dart' as quiz_menu;

class QuizButtonOverlay extends StatefulWidget {
  final MyGame game;

  const QuizButtonOverlay({super.key, required this.game});

  @override
  State<QuizButtonOverlay> createState() => _QuizButtonOverlayState();
}

class _QuizButtonOverlayState extends State<QuizButtonOverlay> {
  bool _showFeedback = false;
  Timer? _feedbackTimer;

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    super.dispose();
  }
  @override
  void initState() {
    super.initState();
    // Start prefetch as soon as the button overlay is created (i.e., phase loaded)
    try {
      quiz_menu.startPrefetchForLevel(widget.game);
    } catch (e) {
      debugPrint('Erro iniciando prefetch do quiz: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool used = quiz_menu.isQuizUsed();
    final Color activeColor = const Color.fromARGB(255, 184, 129, 88);
    final Color inactiveColor = const Color.fromARGB(255, 120, 90, 60);

    return Stack(
      children: [
        // The actual button positioned
        Positioned(
          top: 650,
          right: 20,
          child: GestureDetector(
            onTap: () {
              if (used) {
                // show transient feedback above the button
                setState(() => _showFeedback = true);
                _feedbackTimer?.cancel();
                _feedbackTimer = Timer(const Duration(milliseconds: 2500), () {
                  if (mounted) setState(() => _showFeedback = false);
                });
                return;
              }

              // Open the quiz overlay; the quiz layer will use prefetched data
              widget.game.overlays.add('quiz_menu');
            },
            child: SizedBox(
              width: 60,
              height: 60,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: used ? inactiveColor : activeColor,
                  border: Border.all(
                    color: const Color.fromARGB(255, 137, 83, 41),
                    width: 3,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.quiz,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ),
        ),

        // Transient feedback bubble above the button
        if (_showFeedback)
          Positioned(
            top: 610,
            right: 10,
            child: AnimatedOpacity(
              opacity: _showFeedback ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(2,2))],
                ),
                child: const Text(
                  'Ajuda já utilizada',
                  style: TextStyle(color: Colors.black, fontSize: 12),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
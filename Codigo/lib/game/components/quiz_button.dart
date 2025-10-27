import 'package:flutter/material.dart';
import 'package:ecodefense/game/ecodefense.dart';

class QuizButtonOverlay extends StatelessWidget {
  final MyGame game;

  const QuizButtonOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 650,
      right: 20,
      child: GestureDetector(
        onTap: () {
          game.overlays.add('quiz_menu');
          game.overlays.remove('quiz_button');
        },
        child: SizedBox(
          width: 60,
          height: 60,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color.fromARGB(255, 184, 129, 88),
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
    );
  }
}
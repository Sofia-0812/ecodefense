import 'package:ecodefense/game/managers/music_manager.dart';
import 'package:flutter/material.dart';
import 'package:ecodefense/game/ecodefense.dart';

// BOTÃO DE PAUSE (Overlay)
class PauseButtonOverlay extends StatelessWidget {
  final MyGame game;
  final MusicManager musica = MusicManager();
  
  PauseButtonOverlay({super.key, required this.game});
  
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 20,
      right: 20,
      child: GestureDetector(
        onTap: () {
          //game.pauseEngine();
          game.overlays.add('pause_menu');
          game.overlays.remove('pause_button');
          musica.pause();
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
              Icons.pause,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:ecodefense/routes/routes.dart';
import 'package:ecodefense/game/ecodefense.dart';
import 'package:ecodefense/game/managers/music_manager.dart';

class VictoryOverlay extends StatefulWidget {
  final FlameGame game;
  const VictoryOverlay({super.key, required this.game});

  @override
  State<VictoryOverlay> createState() => _VictoryOverlayState();
}

class _VictoryOverlayState extends State<VictoryOverlay> {
  @override
  void initState() {
    super.initState();
    // Para a música do jogo quando a vitória aparecer
    MusicManager().stop();
    
    // Atualiza o progresso do jogador (desbloqueia próxima fase) e
    // depois volta para a tela de fases.
    try {
      final myGame = widget.game as MyGame;
      myGame.onVictory();

      Future.delayed(const Duration(seconds: 2), () {
        try {
          if (mounted) Navigator.of(context).pushReplacementNamed(
            Routes.fases,
            arguments: myGame.levelIndex,
          );
        } catch (_) {}
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.45),
        child: Center(
          child: Text(
            'VITÓRIA!',
            style: const TextStyle(
              color: Color.fromARGB(255, 80, 200, 120),
              fontFamily: 'VT323',
              fontSize: 72,
              shadows: [Shadow(blurRadius: 6, color: Colors.black, offset: Offset(2, 2))],
            ),
          ),
        ),
      ),
    );
  }
}

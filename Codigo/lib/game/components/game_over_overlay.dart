import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:ecodefense/routes/routes.dart';
// note: no direct dependency on MyGame required here

class GameOverOverlay extends StatefulWidget {
  final FlameGame game;
  const GameOverOverlay({super.key, required this.game});

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay> {

  @override
  void initState() {
    super.initState();
    // Após 2 segundos, volta para a tela de fases
    Future.delayed(const Duration(seconds: 2), () {
      // Tenta navegar de volta para as fases
      try{
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(Routes.fases);
        }
      }catch(e){
        // ignore navigation errors
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.45),
        child: Center(
          child: Text(
            'GAME OVER',
            style: const TextStyle(
              color: Colors.red,
              fontFamily: 'VT323',
              fontSize: 72,
              shadows: [
                Shadow(blurRadius: 4, color: Colors.black, offset: Offset(2,2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

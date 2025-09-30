import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:ecodefense/game/ecodefense.dart';

class GameScreen extends StatelessWidget{

  const GameScreen({super.key});

  @override
  Widget build(BuildContext context){
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: FittedBox(
          fit: BoxFit.fill, // Força o jogo a preencher toda a área, distorcendo se necessário
          child: SizedBox(
            width: 1280, // Largura original do mapa
            height: 736,  // Altura original do mapa
            child: GameWidget(game: MyGame()),
          ),
        ),
      ),
    );
  }

}
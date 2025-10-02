import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:ecodefense/game/ecodefense.dart';

class GameScreen extends StatelessWidget{

  const GameScreen({super.key});

  @override
  Widget build(BuildContext){
    return Scaffold(
      body: Container(
        child: GameWidget(game: MyGame()),
      ),
    );
  }

}
import 'package:ecodefense/game/components/character_selector.dart';
import 'package:ecodefense/game/components/money_display.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:ecodefense/game/ecodefense.dart';

class GameScreen extends StatelessWidget{

  const GameScreen({super.key});

  @override
  Widget build(BuildContext){
    return Scaffold(
      body: Container(
        child: GameWidget<MyGame>.controlled(
          gameFactory: MyGame.new,
          overlayBuilderMap: {
            'character_selector': (context, game) => CharacterSelectorOverlay(game: game),
            'money_display': (context, game) => MoneyDisplayOverlay(game: game),
          },
        ),
      ),
    );
  }

}
import 'package:ecodefense/game/components/character_selector.dart';
import 'package:ecodefense/game/components/money_display.dart';
import 'package:ecodefense/game/components/pause_button.dart';
import 'package:ecodefense/game/components/pause_menu.dart';
import 'package:ecodefense/game/components/quiz_button.dart';
import 'package:ecodefense/game/components/quiz_menu.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:ecodefense/game/ecodefense.dart';
import 'package:ecodefense/progression_graph.dart';
import 'package:ecodefense/game/components/game_over_overlay.dart';
import 'package:ecodefense/game/components/victory_overlay.dart';
import 'package:provider/provider.dart';

class GameScreen extends StatelessWidget{

  const GameScreen({super.key});

  @override
  Widget build(BuildContext context){

    final graph = context.read<ProgressionGraph>();

    // Recupera o argumento passado na rota
    final levelIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 1;

    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: FittedBox(
          fit: BoxFit.fill, 
          child: SizedBox(
            width: 1280, // Largura original do mapa
            height: 736,  // Altura original do mapa
            child: GameWidget<MyGame>.controlled(
              gameFactory: () => MyGame(levelIndex: levelIndex, graph: graph), // Passa o levelIndex e o grafo
              overlayBuilderMap: {
                'character_selector': (context, game) => CharacterSelectorOverlay(game: game),
                'money_display': (context, game) => MoneyDisplayOverlay(game: game),
                'pause_button': (context, game) => PauseButtonOverlay(game: game),
                'pause_menu': (context, game) => PauseMenuOverlay(game: game),
                'quiz_button': (context, game) => QuizButtonOverlay(game: game),
                'quiz_menu': (context, game) => QuizMenuOverlay(game: game, levelIndex: levelIndex),
                'game_over': (context, game) => GameOverOverlay(game: game),
                'victory': (context, game) => VictoryOverlay(game: game),
              },
            ),
          ),
        ),
      ),
    );
  }

}
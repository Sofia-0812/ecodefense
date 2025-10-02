import 'package:ecodefense/screens/history_screen.dart';
import 'package:ecodefense/screens/level_screen.dart';
import 'package:ecodefense/screens/login_screen.dart';
import 'package:ecodefense/screens/quiz_screen.dart';
import 'package:ecodefense/screens/start_screen.dart';
import 'package:flutter/material.dart';
import 'package:ecodefense/screens/game_screen.dart';
import 'package:ecodefense/screens/characters_screen.dart';

class Routes {
  static const home = '/';
  static const jogo = '/jogo';
  static const fases = '/fases';
  static const historinha = '/historinha';
  static const quiz = '/quiz';
  static const characters = '/characters';

  static Map<String, WidgetBuilder> get routes {
    return {
      home: (context) => const StartScreen(),
      jogo: (context) => GameScreen(),
      fases: (context) => const LevelScreen(),
      historinha: (context) => const HistoryScreen(),
      quiz: (context) => const QuizScreen(),
      characters: (context) => CharactersScreen(),
    };
  }
}

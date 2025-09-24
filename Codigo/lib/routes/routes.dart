import 'package:ecodefense/screens/history_screen.dart';
import 'package:ecodefense/screens/level_screen.dart';
import 'package:ecodefense/screens/login_screen.dart';
import 'package:ecodefense/screens/quiz_screen.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:ecodefense/screens/start_screen.dart';
import 'package:ecodefense/game/ecodefense.dart';

class Routes {
  static const home = '/';
  static const jogo = '/jogo';
  static const fases = '/fases';
  static const historinha = '/historinha';
  static const quiz = '/quiz';

  static Map<String, WidgetBuilder> get routes {
    return {
      home: (context) => const LoginScreen(),
      jogo: (context) => GameWidget(game: MyGame()),
      fases: (context) => const LevelScreen(),
      historinha: (context) => const HistoryScreen(),
      quiz: (context) => const QuizScreen(),
    };
  }
}

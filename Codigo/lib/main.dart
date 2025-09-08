import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ecodefense/game/ecodefense.dart';
import 'game/managers/music_manager.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  Flame.device.fullScreen();
  Flame.device.setLandscape();
  await MusicManager().init();
  MyGame game = MyGame();
  runApp(
    GameWidget(game: kDebugMode ? MyGame() : game),
  );
  //runApp(GameWidget(game: game));
}
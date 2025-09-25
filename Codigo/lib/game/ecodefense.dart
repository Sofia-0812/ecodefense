import 'package:flame/camera.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';

class MyGame extends FlameGame {
  late final TiledComponent mapa;
  
  MyGame() {
    camera.viewport = FixedResolutionViewport(resolution: Vector2(1280, 732));
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    mapa = await TiledComponent.load('mapaEcodefense.tmx', Vector2.all(32));
    add(mapa);
    
    overlays.add('character_selector');
    overlays.add('money_display');
  }
}
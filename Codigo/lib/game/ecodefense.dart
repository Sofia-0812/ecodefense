import 'package:flame/camera.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';

class MyGame extends FlameGame{

  late final TiledComponent mapa;

  @override
  Future<void> onLoad() async{
    await super.onLoad();

    camera.viewport = FixedResolutionViewport(resolution: Vector2(1280, 720));

    mapa = await TiledComponent.load('mapaEcodefense.tmx', Vector2.all(32));
    add(mapa);
  }

}
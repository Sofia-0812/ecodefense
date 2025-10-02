import 'package:ecodefense/game/managers/music_manager.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';

class MyGame extends FlameGame {
  
  late final TiledComponent mapa;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    mapa = await TiledComponent.load('mapaEcodefense.tmx', Vector2.all(32));
    add(mapa);
    
    camera.viewfinder.visibleGameSize = Vector2(1280, 736);

    overlays.add('character_selector');
    overlays.add('money_display');
    overlays.add('pause_button');

    MusicManager().playMapMusic();

  }
}
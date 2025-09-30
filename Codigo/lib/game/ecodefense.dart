import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';

class MyGame extends FlameGame with HasCollisionDetection {

  late final TiledComponent mapa;

  @override
  Future<void> onLoad() async{
    await super.onLoad();
    
    // Carrega o mapa
    mapa = await TiledComponent.load('mapaEcodefense.tmx', Vector2.all(32));
    add(mapa);
    
    // Define que a câmera deve mostrar exatamente o tamanho do mapa
    camera.viewfinder.visibleGameSize = Vector2(1280, 736);
  }

}


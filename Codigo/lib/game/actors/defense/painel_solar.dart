import 'package:ecodefense/game/actors/defense/defense_actors.dart';
import 'package:flame_texturepacker/flame_texturepacker.dart';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';

class PainelSolar extends DefenseActor {

  late final Timer _sunTimer;
  final double intervalo = 12.0;

  late final SpriteAnimation _idleAnimation;
  late final SpriteAnimation _fireAnimation;
  
  // Variável para controlar se o sol já saiu neste ciclo de animação
  bool _solJaSpawnou = false; 

  PainelSolar({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles
  }){
    _sunTimer = Timer(intervalo, repeat: true, onTick: fire);
  }

  @override
  Future<void> loadSprite() async {
    try {
      final atlas = await game.atlasFromAssets('actors/defenses/$spriteFolder/painel.atlas');
      final spritesRaw = atlas.findSpritesByName('painel');
      
      final sprites = spritesRaw.map((s) => Sprite(s.image, srcPosition: s.srcPosition, srcSize: s.srcSize)).toList();

      _idleAnimation = SpriteAnimation.spriteList(
        [sprites[0], sprites[1]],
        stepTime: 0.5, 
        loop: true,
      );

      _fireAnimation = SpriteAnimation.spriteList(
        [
          sprites[2], sprites[2], 
          sprites[3], sprites[3], sprites[3], sprites[3], sprites[3],
          sprites[2], sprites[2]
        ],
        stepTime: 0.25, 
        loop: false, 
      );

      animation = _idleAnimation;

      if (sprites.isNotEmpty) {
        size = sprites.first.srcSize * 1.08;
      }
    } catch (e) {
      debugPrint('Erro ao carregar sprite do Painel Solar: $e');
    }
  }

  @override
  Future<void> onLoad() async{
    await super.onLoad();
    _sunTimer.start();
  }

  @override
  void updateBehavior(double dt){
    _sunTimer.update(dt);

    // Lógica para sincronizar o Spawn com o Frame
    if (animation == _fireAnimation) {
      
      if (animationTicker != null && 
          animationTicker!.currentIndex == 2 && 
          !_solJaSpawnou) {
            
        spawnarSolReal();
        _solJaSpawnou = true; // Trava para não spawnar de novo neste ciclo
      }

      // Voltar para animação dormindo quando acabar
      if (animationTicker?.done() ?? false) {
        animation = _idleAnimation;
      }
    }
  }

  @override
  void fire(){
    // Apenas inicia a animação visual e reseta a trava
    animation = _fireAnimation;
    animationTicker?.reset();
    _solJaSpawnou = false; // Permite que o sol nasça quando chegar no frame certo
  }

  void spawnarSolReal() {
    Vector2 pos = Vector2(position.x, position.y - 75);
    game.sunManager.spawnSunAt(pos, moveDown: false);
    debugPrint('Sol spawnado no frame exato em $position');
  }
}
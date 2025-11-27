import 'package:ecodefense/game/actors/enemy/enemy_actors.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flame_texturepacker/flame_texturepacker.dart';

class MachadoDesmatador extends EnemyActor {

  MachadoDesmatador({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles,
    required super.lane,
  });

  @override
  Future<void> loadSprite() async{

    try{

      // Carrega o Atlas 
      final atlas = await game.atlasFromAssets('actors/enemies/$spriteFolder/machado.atlas');
      // Cria a lista de sprites para a animação
      final sprites = atlas.findSpritesByName('machado');
      // Cria a animação
      animation = SpriteAnimation.spriteList(
        sprites,
        stepTime: 0.25, 
        loop: true,
      );
      if (animation != null && animation!.frames.isNotEmpty) {
        size = sprites.first.srcSize * 1.08;
      }
    }catch(e){
      debugPrint('Erro ao carregar sprite do Machado: $e');
    }

  }

  @override
  void updateBehavior(double dt){
    //Comportamento específico do machado
  }

  @override
  void render(Canvas canvas) {
    // Fazer subir e descer um pouco vizualmente
    final int currentFrameIndex = animationTicker?.currentIndex ?? 0;
    final double bobOffset = (currentFrameIndex % 2 != 0) ? 1.0 : 0.0;
    canvas.save();
    canvas.translate(0, bobOffset);
    super.render(canvas);
    canvas.restore();
  }
}
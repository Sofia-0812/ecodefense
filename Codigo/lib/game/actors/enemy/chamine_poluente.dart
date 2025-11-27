import 'package:ecodefense/game/actors/enemy/enemy_actors.dart';
import 'package:flame/components.dart';
import 'package:flame_texturepacker/flame_texturepacker.dart';
import 'package:flutter/material.dart';

class ChaminePoluente extends EnemyActor {

  ChaminePoluente({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles,
    required super.lane,
  });

  @override
  Future<void> loadSprite() async{

    try{
        // Carrega o Atlas 
      final atlas = await game.atlasFromAssets('actors/enemies/$spriteFolder/chamine.atlas');
      // Cria a lista de sprites para a animação
      final sprites = atlas.findSpritesByName('chamine');
      // Cria a animação
      animation = SpriteAnimation.spriteList(
        sprites,
        stepTime: 0.2, 
        loop: true,
      );
      if (animation != null && animation!.frames.isNotEmpty) {
        size = sprites.first.srcSize * 1.05;
      }
    }catch(e){
      debugPrint('Erro ao carregar sprite da Chaminé: $e');
    }

  }

  @override
  void updateBehavior(double dt){
    //Comportamento específico da chaminé
  }

  @override
  void render(Canvas canvas) {
    final List<double> frameOffsets = [0.0, 1.0, 0.0, 1.5];
    final int currentIndex = animationTicker?.currentIndex ?? 0;
    final double currentOffset = (currentIndex < frameOffsets.length) 
        ? frameOffsets[currentIndex] 
        : 0.0;

    canvas.save();
    canvas.translate(0, currentOffset);
    super.render(canvas);
    canvas.restore();
  }
  
}
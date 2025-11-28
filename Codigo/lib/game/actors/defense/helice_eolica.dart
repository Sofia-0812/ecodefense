import 'package:ecodefense/game/actors/defense/defense_actors.dart';
import 'package:ecodefense/game/actors/projectiles/projectile.dart';
import 'package:flame/components.dart';
import 'package:flame_texturepacker/flame_texturepacker.dart';
import 'package:flutter/material.dart';

class HeliceEolica extends DefenseActor {

  late Sprite projectileSprite;

  HeliceEolica({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles,
  });

  @override
  Future<void> loadSprite() async {
    try {
      final atlas = await game.atlasFromAssets('actors/defenses/$spriteFolder/helice.atlas');
      
      final spritesRaw = atlas.findSpritesByName('helice');
      
      final sprites = spritesRaw.map((s) => Sprite(s.image, srcPosition: s.srcPosition, srcSize: s.srcSize)).toList();

      // Cria a animação 
      animation = SpriteAnimation.spriteList(
        sprites,
        stepTime: 0.15, 
        loop: true,
      );

      anchor = Anchor.bottomCenter;


      if (sprites.isNotEmpty) {
        size = sprites.first.srcSize * 1.08;
      }

      projectileSprite = await game.loadSprite('actors/projectiles/$spriteFolder/projectile.png');
      debugPrint('Sprite da Hélice carregado e estabilizado.');

    } catch (e) {
      debugPrint('Erro ao carregar sprite da Hélice Eólica: $e');
    }
  }

  @override
  void updateBehavior(double dt) {
    // Lógica de update normal
  }

  @override
  void fire() {
    final double spawnX = size.x / 2 + 5; 
    double alturaDoTiro = size.y * 0.75; 

    Vector2 spawnPos = Vector2(
      position.x + spawnX, 
      position.y - alturaDoTiro 
    );

    final projectile = ProjHelice(
      sprite: projectileSprite,
      position: spawnPos, 
      damage: attack, 
    );
    game.add(projectile);
  }
}
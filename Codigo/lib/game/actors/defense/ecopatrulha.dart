import 'package:ecodefense/game/actors/defense/defense_actors.dart';
import 'package:ecodefense/game/actors/projectiles/projectile.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class EcoPatrulha extends DefenseActor {

  late Sprite projectileSprite;

  EcoPatrulha({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles,
  });

  @override
  Future<void> loadSprite() async {
    try {
      final sprite = await game.loadSprite('actors/defenses/$spriteFolder/idle.PNG');
      // Cria uma animação de 1 frame
      animation = SpriteAnimation.spriteList(
        [sprite],
        stepTime: 1,
        loop: false,
      );
      size = sprite.srcSize * 1.08;
      projectileSprite = await game.loadSprite('actors/projectiles/$spriteFolder/projectile.png');
      debugPrint('Sprite carregado: actors/defenses/$spriteFolder/idle.png');
    } catch (e) {
      debugPrint('Erro ao carregar sprite da EcoPatrulha: $e');
    }
  }

  @override
  void updateBehavior(double dt) {
  }

  @override
  void fire() {

    final double spawnX = size.x / 2 + 5;
    double alturaDoTiro = size.y * 0.68;

    Vector2 spawnPos = Vector2(
      position.x + spawnX, 
      position.y - alturaDoTiro 
    );

    // Cria o projétil
    final projectile = ProjEcoPatrulha(
      sprite: projectileSprite,
      position: spawnPos, 
      damage: attack, 
    );
    game.add(projectile);
  }
  
}
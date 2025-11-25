import 'package:ecodefense/game/actors/defense/defense_actors.dart';
import 'package:ecodefense/game/actors/projectiles/projectile.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class OnibusEletrico extends DefenseActor {

  late Sprite projectileSprite;

  OnibusEletrico({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles,
  });

  @override
  Future<void> loadSprite() async {
    try {
      sprite = await game.loadSprite('actors/defenses/$spriteFolder/idle.png');
      projectileSprite = await game.loadSprite('actors/projectiles/$spriteFolder/projectile.png');
      debugPrint('Sprite carregado: actors/defenses/$spriteFolder/idle.png');
    } catch (e) {
      debugPrint('Erro ao carregar sprite do Ônibus Elétrico: $e');
    }
  }

  @override
  void updateBehavior(double dt) {
  }

  @override
  void fire() {

    final double spawnX = size.x / 2 + 5;
    
    // Cria o projétil
    final projectile = ProjOnibus(
      sprite: projectileSprite,
      position: position.clone()..add(Vector2(spawnX, 0)), 
      damage: attack, 
    );
    game.add(projectile);
  }
}
import 'package:ecodefense/game/actors/enemy/enemy_actors.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class MachadoDesmatador extends EnemyActor {
  MachadoDesmatador({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles,
  });

  @override
  Future<void> loadSprite() async {
    try {
      sprite = await Sprite.load('actors/enemies/$spriteFolder/idle.png');
      debugPrint('Sprite carregado: actors/enemies/$spriteFolder/idle.png');
    } catch (e) {
      debugPrint('Erro ao carregar sprite da Árvore Protetora: $e');
    }
  }

  @override
  void updateBehavior(double dt) {
  }
}
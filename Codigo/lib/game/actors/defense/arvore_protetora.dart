import 'package:ecodefense/game/actors/defense/defense_actors.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class ArvoreProtetora extends DefenseActor {
  ArvoreProtetora({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles,
  });

  @override
  Future<void> loadSprite() async {
    try {
      sprite = await Sprite.load('actors/defenses/$spriteFolder/idle.png');
      debugPrint('Sprite carregado: actors/defenses/$spriteFolder/idle.png');
    } catch (e) {
      debugPrint('Erro ao carregar sprite da Árvore Protetora: $e');
    }
  }

  @override
  void updateBehavior(double dt) {
  }
}
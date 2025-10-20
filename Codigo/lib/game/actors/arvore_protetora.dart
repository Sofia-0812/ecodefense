import 'package:ecodefense/game/actors/defense_actors.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class ArvoreProtetora extends DefenseActor {
  ArvoreProtetora({
    required super.data,
    required super.gridPosition,
  });

  @override
  Future<void> loadSprite() async {
    try {
      sprite = await Sprite.load('$spriteFolder/idle.png');
      debugPrint('Sprite carregado: $spriteFolder/idle.png');
    } catch (e) {
      debugPrint('Erro ao carregar sprite da Árvore Protetora: $e');
    }
  }

  @override
  void updateBehavior(double dt) {
  }
}
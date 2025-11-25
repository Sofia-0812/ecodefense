import 'package:ecodefense/game/actors/defense/defense_actors.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class PainelSolar extends DefenseActor {
  PainelSolar({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles
  });

  @override
  Future<void> loadSprite() async {
    try {
      sprite = await Sprite.load('actors/defenses/$spriteFolder/idle.PNG');
      debugPrint('Sprite carregado: actors/defenses/$spriteFolder/idle.png');
    } catch (e) {
      debugPrint('Erro ao carregar sprite do Painel Solar: $e');
    }
  }

  @override
  void updateBehavior(double dt) {
  }

  // Nessa classe o fire var ser para mandar os solzinhos depois
  @override
  void fire() {
  }
}
import 'package:ecodefense/game/actors/enemy/enemy_actors.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class CarroPoluente extends EnemyActor {

  CarroPoluente({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles,
    required super.lane,
  });

  @override
  Future<void> loadSprite() async{

    try{
      sprite = await Sprite.load('actors/enemies/$spriteFolder/idle.png');
      size = Vector2.all(cellSize * 0.8);
      debugPrint('Sprite carregado: actors/enemies/$spriteFolder/idle.png');
    }catch(e){
      debugPrint('Erro ao carregar sprite do Carro: $e');
    }

  }

  @override
  void updateBehavior(double dt){
    // Comportamento específico do carro (ex: mais rápido)
  }
  
}
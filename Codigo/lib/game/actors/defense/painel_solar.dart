import 'package:ecodefense/game/actors/defense/defense_actors.dart';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';

class PainelSolar extends DefenseActor {

  late final Timer _sunTimer;
  final double intervalo = 12.0;

  PainelSolar({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles
  }){
    _sunTimer = Timer(intervalo, repeat: true, onTick: fire);
  }

  @override
  Future<void> loadSprite() async {
    try {
      sprite = await game.loadSprite('actors/defenses/$spriteFolder/idle.PNG');
      debugPrint('Sprite carregado: actors/defenses/$spriteFolder/idle.png');
    } catch (e) {
      debugPrint('Erro ao carregar sprite do Painel Solar: $e');
    }
  }

  @override
  Future<void> onLoad() async{
    await super.onLoad();
    _sunTimer.start();
  }

  @override
  void updateBehavior(double dt){
    _sunTimer.update(dt);
  }

  @override
  void fire(){
    final game = gameRef;

    game.sunManager.spawnSunAt(position);
    debugPrint('Sol spawnado em $position');
  }
}
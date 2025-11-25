import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'dart:math';

/// Sol coletável simples
class Sun extends SpriteComponent with TapCallbacks, HasGameRef {
  final int value;
  final Function(int value) onCollected;
  
  bool isCollected = false;
  bool isFalling = true;
  double fallSpeed = 100.0;
  final double targetY;
  
  Sun({
    required Vector2 startPosition,
    required this.targetY,
    required this.value,
    required this.onCollected,
  }) : super(
    position: startPosition,
    size: Vector2.all(60),
    anchor: Anchor.center,
  );
  
  @override
  Future<void> onLoad() async{
    await super.onLoad();
    
    try{
      sprite = await gameRef.loadSprite('actors/enemies/carro/idle.PNG');
    }catch(e){
      print('Erro: ${e}');
    }
  }
  
  @override
  void update(double dt){
    super.update(dt);
    
    if(isCollected){
      return;
    }
    
    // Cai até a posição
    if(isFalling){

      if(position.y < targetY){
        position.y += fallSpeed * dt;
        
        if(position.y >= targetY){
          position.y = targetY;
          isFalling = false;
        }
      }else{
        position.y -= fallSpeed * dt;

        if(position.y <= targetY){
          position.y = targetY;
          isFalling = false;
        }
      }

    }
  }
  
  @override
  void onTapDown(TapDownEvent event){
    if(!isCollected && !isFalling){
      isCollected = true;
      onCollected(value);
      removeFromParent();
    }
  }
}

class SunManager extends Component with HasGameRef {
  final Function(int value) onSunCollected;
  final double spawnInterval;
  final int sunValue;
  
  double spawnTimer = 0;
  final Random random = Random();
  
  final double minX;
  final double maxX;
  final double startY;
  final double minY;
  final double maxY;
  
  SunManager({
    required this.onSunCollected,
    this.spawnInterval = 10.0,
    this.sunValue = 25,
    this.minX = 200,
    this.maxX = 1100,
    this.startY = -50,
    this.minY = 150,
    this.maxY = 600,
  });
  
  @override
  void update(double dt){
    super.update(dt);
    
    spawnTimer += dt;
    
    if(spawnTimer >= spawnInterval){
      spawnTimer = 0;
      _spawnSun();
    }
  }
  
  void _spawnSun(){
    final x = minX + random.nextDouble() * (maxX - minX);
    final targetY = minY + random.nextDouble() * (maxY - minY);
    
    final sun = Sun(
      startPosition: Vector2(x, startY),
      targetY: targetY,
      value: sunValue,
      onCollected: onSunCollected,
    );
    
    gameRef.add(sun);
  }

  void spawnSunAt(Vector2 position, {int? customValue}){

    final y = position.y;
    final targetY = position.y - 30;

    final sun = Sun(
      startPosition: Vector2(position.x, y),
      targetY: targetY,
      value: customValue ?? sunValue,
      onCollected: onSunCollected,
    );
    
    gameRef.add(sun);
  }

}
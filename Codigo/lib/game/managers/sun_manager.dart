import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'dart:math';
import 'package:flame/game.dart';

/// Sol coletável simples
class Sun extends SpriteComponent with TapCallbacks, HasGameReference<FlameGame> {
  final int value;
  final Function(int value) onCollected;
  
  // Define a direção. True = Desce, False = Sobe.
  final bool isFalling; 

  bool isCollected = false;
  double speed = 30.0; 

  Sun({
    required Vector2 startPosition,
    required this.value,
    required this.onCollected,
    this.isFalling = true, // Default é cair
  }) : super(
          position: startPosition,
          anchor: Anchor.center,
          priority: 10,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    try {
      sprite = await game.loadSprite('actors/projectiles/painelSolar/projectile.png');
      if (sprite != null) {
        size = sprite!.srcSize * 1.8;
      }
    } catch (e) {
      print('Erro ao carregar sprite: ${e}');
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isCollected) return;

    if (isFalling) {
      position.y += speed * dt;

      // Remove se sair por baixo
      if (position.y > game.size.y + (height / 2)) {
        removeFromParent();
      }
    } else {
      position.y -= speed * dt; 

      // Remove se sair por cima (Y negativo)
      if (position.y < -height) {
        removeFromParent();
      }
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!isCollected) {
      isCollected = true;
      onCollected(value);
      removeFromParent();
    }
  }
}

class SunManager extends Component with HasGameReference<FlameGame> {
  final Function(int value) onSunCollected;
  final double spawnInterval;
  final int sunValue;

  double spawnTimer = 0;
  final Random random = Random();

  final double minX;
  final double maxX;
  final double startY; // Posição Y onde nasce (geralmente acima da tela)

  SunManager({
    required this.onSunCollected,
    this.spawnInterval = 10.0,
    this.sunValue = 25,
    this.minX = 200,
    this.maxX = 1100,
    this.startY = -50, // Nasce um pouco acima da tela
  });

  @override
  void update(double dt) {
    super.update(dt);

    spawnTimer += dt;

    if (spawnTimer >= spawnInterval) {
      spawnTimer = 0;
      _spawnSun();
    }
  }

  void _spawnSun() {
    final x = minX + random.nextDouble() * (maxX - minX);
    
    // Não precisamos mais calcular targetY, pois ele vai cair infinito
    final sun = Sun(
      startPosition: Vector2(x, startY),
      value: sunValue,
      onCollected: onSunCollected,
    );

    game.add(sun);
  }

  void spawnSunAt(Vector2 position, {int? customValue, bool moveDown = true}) {
    // Cria o sol na posição exata passada 
    final sun = Sun(
      startPosition: position,
      value: customValue ?? sunValue,
      onCollected: onSunCollected,
      isFalling: moveDown
    );

    game.add(sun);
  }
}
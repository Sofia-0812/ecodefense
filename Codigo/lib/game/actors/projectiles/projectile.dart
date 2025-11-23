import 'package:flame/components.dart';
// import 'package:flame/collisions.dart'; Importante para colisões futuras
import 'package:flame/game.dart';

abstract class BaseProjectile extends SpriteComponent with HasGameReference<FlameGame>{
  final double speed;
  final int damage; 

  BaseProjectile({
    required Sprite sprite,
    required Vector2 position,
    required this.damage, 
    this.speed = 50,   
  }) : super(sprite: sprite, position: position, size: sprite.srcSize * 1.3, anchor: Anchor.centerLeft);

  @override
  void update(double dt) {
    super.update(dt);

    // Movimento simples: Apenas soma no X (para direita)
    position.x += speed * dt;

    // Remove se sair da tela 
    if (position.x > game.size.x + width) {
      removeFromParent();
    }
  }
}

class ProjArvore extends BaseProjectile {
  ProjArvore({
    required super.sprite, 
    required super.position, 
    required super.damage,
  }); 
}

class ProjEcoPatrulha extends BaseProjectile {
  ProjEcoPatrulha({
    required super.sprite, 
    required super.position, 
    required super.damage,
  }); 
}

class ProjHelice extends BaseProjectile {
  ProjHelice({
    required super.sprite, 
    required super.position, 
    required super.damage,
  }); 
}

class ProjOnibus extends BaseProjectile {
  ProjOnibus({
    required super.sprite, 
    required super.position, 
    required super.damage,
  }); 
}
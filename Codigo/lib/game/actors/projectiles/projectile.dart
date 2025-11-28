import 'package:ecodefense/game/ecodefense.dart';
import 'package:flame/components.dart';
import 'package:ecodefense/game/actors/enemy/enemy_actors.dart';
import 'package:ecodefense/game/managers/grid_manager.dart';

abstract class BaseProjectile extends SpriteComponent with HasGameReference<MyGame>{
  final double speed;
  final int damage; 

  double? _gridEndX;

  BaseProjectile({
    required Sprite sprite,
    required Vector2 position,
    required this.damage, 
    this.speed = 50,   
  }) : super(sprite: sprite, position: position, size: sprite.srcSize * 1.3, anchor: Anchor.centerLeft, ){
    priority = 2;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final gridManager = game.children.whereType<GridManager>().firstOrNull;

    if (gridManager != null) {
      _gridEndX = gridManager.offsetPxX + (gridManager.cols * gridManager.cellSizePx);
    } else {
      _gridEndX = game.size.x;
    }
  }
   
  @override
  void update(double dt) {
    super.update(dt);

    // Movimento simples: Apenas soma no X (para direita)
    position.x += speed * dt;

    // Remove se sair do Grid
    if (position.x > (_gridEndX ?? game.size.x) + width) {
      removeFromParent();
      return;
    }

    final projectileRect = toRect();

    // Checa colisões com inimigos e aplica dano conforme tipo do projétil.
    for (final enemy in game.children.whereType<EnemyActor>()) {
      if (projectileRect.overlaps(enemy.toRect())) {
        // Determina o attackerId apropriado para este projétil
        int attackerId;
        if (this is ProjArvore) {
          attackerId = 5; // Árvore Protetora
        } else if (this is ProjHelice) {
          attackerId = 2; // Hélice Eólica
        } else if (this is ProjOnibus) {
          attackerId = 8; // Ônibus Elétrico
        } else if (this is ProjEcoPatrulha) {
          attackerId = 6; // EcoPatrulha (atinge todos)
        } else {
          // Por segurança, se for um projétil desconhecido, continue
          continue;
        }

        // Aplica dano (a lógica de `takeDamage` só diminui vida se for fraqueza)
        enemy.takeDamage(damage, attackerId);

        // Se o inimigo é vulnerável a esse attackerId, removemos o projétil
        final enemyWeak = (enemy.weakAgainst.contains(attackerId));
        if (enemyWeak) {
          removeFromParent();
          break; // projétil já removido, sai do loop
        }
        // caso contrário, o projétil atravessa o inimigo errado
      }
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
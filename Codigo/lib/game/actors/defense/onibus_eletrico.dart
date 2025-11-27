import 'package:ecodefense/game/actors/defense/defense_actors.dart';
import 'package:ecodefense/game/actors/projectiles/projectile.dart';
import 'package:flame/components.dart';
import 'package:flame_texturepacker/flame_texturepacker.dart';
import 'package:flutter/material.dart';

class OnibusEletrico extends DefenseActor {

  late Sprite projectileSprite;

  late final SpriteAnimation _idleAnimation;
  late final SpriteAnimation _fireAnimation;

  bool _disparou = false;

  OnibusEletrico({
    required super.data,
    required super.gridPosition,
    required super.gridOffsetTiles,
  });

  @override
  Future<void> loadSprite() async {
    try {
      final atlas = await game.atlasFromAssets('actors/defenses/$spriteFolder/onibus.atlas');
      
      final spritesRaw = atlas.findSpritesByName('onibus');
      final sprites = spritesRaw.map((s) => Sprite(
        s.image, 
        srcPosition: s.srcPosition, 
        srcSize: s.srcSize
      )).toList();

      _idleAnimation = SpriteAnimation.spriteList(
        [sprites[0], sprites[2]],
        stepTime: 0.25, 
        loop: true,
      );

      _fireAnimation = SpriteAnimation.spriteList(
        [
          sprites[0], 
          sprites[1],
          sprites[2], 
          sprites[3], 
          sprites[4],
          sprites[5]
        ],
        stepTime: 0.25, 
        loop: false, 
      );

      animation = _idleAnimation;

      if (sprites.isNotEmpty) {
        size = sprites.first.srcSize * 1.08;
      }

      projectileSprite = await game.loadSprite('actors/projectiles/$spriteFolder/projectile.png');
    } catch (e) {
      debugPrint('Erro ao carregar sprite do Ônibus Elétrico: $e');
    }
  }

  @override
  void updateBehavior(double dt) {
    
    // Se estiver na animação de tiro
    if (animation == _fireAnimation) {
      
      if (animationTicker != null && 
          animationTicker!.currentIndex == 2 && 
          !_disparou) {
        
        _spawnProjectile();
        _disparou = true; // Trava para não criar mais projéteis
      }

      // Quando a animação acabar, volta para Idle
      if (animationTicker?.done() ?? false) {
        animation = _idleAnimation;
      }
    }
  }

  @override
  void fire() {
    // Apenas inicia a animação e destrava o tiro
    animation = _fireAnimation;
    animationTicker?.reset();
    _disparou = false;
  }

  void _spawnProjectile() {
    // position.x: É o centro horizontal (por ser BottomCenter)
    // position.y: É o pé da árvore
    
    double alturaDoTiro = size.y * 0.85; 
    double offsetX = 5; // Um pouco pra direita

    Vector2 spawnPos = Vector2(
      position.x + offsetX, 
      position.y - alturaDoTiro 
    );

    // Cria o projétil
    final projectile = ProjOnibus(
      sprite: projectileSprite,
      position: spawnPos, 
      damage: attack, 
    );
    game.add(projectile);
  }
}
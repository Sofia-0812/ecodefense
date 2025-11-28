import 'package:ecodefense/game/ecodefense.dart';
import 'package:flame/components.dart';
import 'package:ecodefense/game/actors/defense/helice_eolica.dart';
import 'package:ecodefense/game/actors/defense/arvore_protetora.dart';
import 'package:ecodefense/game/actors/defense/onibus_eletrico.dart';
import 'package:ecodefense/game/actors/defense/painel_solar.dart';
import 'package:ecodefense/game/actors/defense/ecopatrulha.dart';
import 'package:ecodefense/game/components/health_bar.dart';

/// Classe base abstrata para todos os personagens de defesa
abstract class DefenseActor extends SpriteAnimationComponent with HasGameReference<MyGame> {
  final Vector2 gridPosition;
  final Map<String, dynamic> data;
  final double cellSize;
  final Vector2 gridOffsetTiles;

  // Atributos comuns
  late final String name;
  late final String spriteFolder;
  
  // Atributos de combate 
  late int health;
  late final int maxHealth;
  late final int attack;
  late final double attackSpeed;

  late Timer _shootTimer; // Temporizador para atirar

  DefenseActor({
    required this.gridPosition,
    required this.data,
    required this.gridOffsetTiles,
    this.cellSize = 32 * 3, // Cada célula tem 3 tiles
  }) {
    name = data['name'] ?? 'Defesa';
    spriteFolder = data['spriteFolder'] ?? '';

    // Carrega atributos de combate
    final attributes = data['attributes'] as Map<String, dynamic>? ?? {};
    health = attributes['health'] ?? 100;
    maxHealth = health;
    attack = attributes['attack'] ?? 5;
    attackSpeed = (attributes['attackSpeed'] ?? 1.0).toDouble();

    if(attack > 0){
      _shootTimer = Timer(attackSpeed, repeat: true, onTick: fire);
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Carrega o sprite do personagem
    await loadSprite();

    priority = 5;
    
   anchor = Anchor.bottomCenter;
    
    //Posiciona o inimigo no final da raia
    position = Vector2(
      (gridOffsetTiles.x + gridPosition.x * 3 + 1.5) * (cellSize / 3),
      (gridOffsetTiles.y + (gridPosition.y + 1) * 3) * (cellSize / 3) - 4,
    );

    // Adiciona barra de vida
    final healthBar = HealthBar(
      getCurrentHealth: () => health,
      getMaxHealth: () => maxHealth,
      barWidth: cellSize * 0.45,
      barHeight: 7,
      position: Vector2(0, -12),
    );
    add(healthBar);

    if(attack > 0){
      _shootTimer.start();
    }

  }

  // Método abstrato - cada personagem implementa seu próprio carregamento de sprite
  Future<void> loadSprite();

  // Método abstrato - cada personagem tem seu próprio comportamento de atualização
  void updateBehavior(double dt);

  @override
  void update(double dt) {
    super.update(dt);
    updateBehavior(dt);
    if(attack > 0){
      _shootTimer.update(dt);
    }
  }

  // Callback quando o personagem morre
  void onDeath() {
    removeFromParent();
  }

  // Aplica dano à defesa; quando chega a zero, chama onDeath
  void takeDamage(int damage) {
    health -= damage;
    if (health <= 0) {
      health = 0;
      onDeath();
    }
  }

  // Método abstrato
  void fire();

  // Factory Method - Cria o personagem correto baseado no className
  static DefenseActor createFromData(
    Map<String, dynamic> data,
    Vector2 gridPosition,
    Vector2 gridOffsetTiles,
  ) {
    final className = data['className'] as String?;
    
    switch (className) {
      case 'HeliceEolica':
        return HeliceEolica(data: data, gridPosition: gridPosition, gridOffsetTiles: gridOffsetTiles);
      case 'PainelSolar':
        return PainelSolar(data: data, gridPosition: gridPosition, gridOffsetTiles: gridOffsetTiles);
      case 'ArvoreProtetora':
        return ArvoreProtetora(data: data, gridPosition: gridPosition, gridOffsetTiles: gridOffsetTiles);
      case 'EcoPatrulha':
        return EcoPatrulha(data: data, gridPosition: gridPosition, gridOffsetTiles: gridOffsetTiles);
      case 'OnibusEletrico':
        return OnibusEletrico(data: data, gridPosition: gridPosition, gridOffsetTiles: gridOffsetTiles);
      default:
        throw Exception('Personagem desconhecido: $className');
    }
  }
}
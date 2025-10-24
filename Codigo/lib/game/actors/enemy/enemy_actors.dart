import 'package:flame/components.dart';
import 'package:ecodefense/game/actors/enemy/chamine_poluente.dart';
import 'package:ecodefense/game/actors/enemy/machado_desmatador.dart';
import 'package:ecodefense/game/actors/enemy/carro_poluente.dart';

/// Classe base abstrata para todos os personagens inimigos
abstract class EnemyActor extends SpriteComponent {
  final Vector2 gridPosition;
  final Map<String, dynamic> data;
  final double cellSize;
  final Vector2 gridOffsetTiles;

  // Atributos comuns
  late final String name;
  late final String mainDefense;
  late final String spriteFolder;
  
  // Atributos de combate
  late final int health;
  late final int maxHealth;
  late final int attack;
  late final List<int> weakAgainst;
  late final double attackSpeed;
  late final double moveSpeed;

  EnemyActor({
    required this.gridPosition,
    required this.data,
    required this.gridOffsetTiles,
    this.cellSize = 32 * 3, // Cada célula tem 3 tiles
  }) {
    name = data['name'] ?? 'Inimigo';
    mainDefense = data['main_defense'] ?? '';
    spriteFolder = data['spriteFolder'] ?? '';
    
    // Carrega atributos de combate
    final attributes = data['attributes'] as Map<String, dynamic>? ?? {};
    health = attributes['health'] ?? 100;
    maxHealth = health;
    attack = attributes['attack'] ?? 5;
    weakAgainst = List<int>.from(attributes['weakAgainst'] ?? []);
    attackSpeed = (attributes['attackSpeed'] ?? 1.0).toDouble();
    moveSpeed = (attributes['moveSpeed'] ?? 0.5).toDouble();
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Carrega o sprite do personagem
    await loadSprite();
    
    position = Vector2(
      (gridOffsetTiles.x + gridPosition.x * 3 + 1.5) * (cellSize / 3),
      (gridOffsetTiles.y + gridPosition.y * 3 + 1.5) * (cellSize / 3),
    );
    anchor = Anchor.center;
  }

  // Método abstrato - cada personagem implementa seu próprio carregamento de sprite
  Future<void> loadSprite();

  // Método abstrato - cada personagem tem seu próprio comportamento de atualização
  void updateBehavior(double dt);

  @override
  void update(double dt) {
    super.update(dt);
    updateBehavior(dt);
  }

  // Método para receber dano
  void takeDamage(int damage, int attackerId) {
    // Verifica se o atacante é uma fraqueza
    final damageMultiplier = weakAgainst.contains(attackerId) ? 1.5 : 1.0;
    final finalDamage = (damage * damageMultiplier).round();
    
    health -= finalDamage;
    
    if (health <= 0) {
      health = 0;
      onDeath();
    }
  }

  // Callback quando o personagem morre
  void onDeath() {
    removeFromParent();
  }

  // Factory Method - Cria o inimigo correto baseado no className
  static EnemyActor createFromData(
    Map<String, dynamic> data,
    Vector2 gridPosition,
    Vector2 gridOffsetTiles,
  ) {
    final className = data['className'] as String;
    
    switch (className) {
      case 'ChaminePoluente':
        return ChaminePoluente(data: data, gridPosition: gridPosition, gridOffsetTiles: gridOffsetTiles);
      case 'MachadoDesmatador':
        return MachadoDesmatador(data: data, gridPosition: gridPosition, gridOffsetTiles: gridOffsetTiles);
      case 'CarroPoluente':
        return CarroPoluente(data: data, gridPosition: gridPosition, gridOffsetTiles: gridOffsetTiles);
      default:
        throw Exception('Inimigo desconhecido: ID $className');
    }
  }
}
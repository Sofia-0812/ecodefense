import 'package:ecodefense/game/ecodefense.dart';
import 'package:flame/components.dart';
import 'package:ecodefense/game/actors/defense/helice_eolica.dart';
import 'package:ecodefense/game/actors/defense/arvore_protetora.dart';
import 'package:ecodefense/game/actors/defense/onibus_eletrico.dart';
import 'package:ecodefense/game/actors/defense/painel_solar.dart';
import 'package:ecodefense/game/actors/defense/ecopatrulha.dart';
import 'package:flame/game.dart';
import 'package:ecodefense/game/components/health_bar.dart';

/// Classe base abstrata para todos os personagens de defesa
abstract class DefenseActor extends SpriteComponent with HasGameRef<MyGame> {
  final Vector2 gridPosition;
  final Map<String, dynamic> data;
  final double cellSize;
  final Vector2 gridOffsetTiles;

  // Atributos comuns
  late final String name;
  // late final int cost; tem que adicionar ainda
  late final String spriteFolder;
  
  // Atributos de combate (temos que definir ainda)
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
    
    position = Vector2(
      (gridOffsetTiles.x + gridPosition.x * 3 + 1.5) * (cellSize / 3),
      (gridOffsetTiles.y + gridPosition.y * 3 + 1.5) * (cellSize / 3),
    );
    anchor = Anchor.center;

    // Adiciona health bar centralizada acima da "cabeça" do sprite
    final healthBar = HealthBar(
      getCurrentHealth: () => health,
      getMaxHealth: () => maxHealth,
      // largura da barra (texto é reservado internamente)
      barWidth: cellSize * 0.45,
      barHeight: 7,
        position: Vector2.zero(),
    );
    // colocar o centro da barra no ponto escolhido para ficar sobre a cabeça
    healthBar.anchor = Anchor.center;
    
      // Se o sprite já tiver tamanho, calcule o offset para colar a barra na cabeça.
      if (size.x > 0 && size.y > 0) {
        // top of sprite is at -size.y/2 when anchor = center; colocamos a barra
        // exatamente colada (sem gap). Também deslocamos um pouco para a direita.
        final double rightOffset = healthBar.size.x * 0.12; // pequeno deslocamento à direita
        // sobrepor alguns pixels para colar ainda mais na cabeça (-4 pixels)
        healthBar.position = Vector2(rightOffset, -size.y / 2 - healthBar.size.y / 2 - -8);
      } else {
        // fallback para grid-based offset (colado e sobreposto)
        healthBar.position = Vector2(healthBar.size.x * 0.12, -cellSize * 0.32 - 4);
      }
    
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
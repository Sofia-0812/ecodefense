import 'package:flame/components.dart';
import 'package:ecodefense/game/actors/helice_eolica.dart';
import 'package:ecodefense/game/actors/arvore_protetora.dart';
import 'package:ecodefense/game/actors/onibus_eletrico.dart';
import 'package:ecodefense/game/actors/painel_solar.dart';
import 'package:ecodefense/game/actors/ecopatrulha.dart';

/// Classe base abstrata para todos os personagens de defesa
abstract class DefenseActor extends SpriteComponent {
  final Vector2 gridPosition;
  final Map<String, dynamic> data;
  final double tileSize;

  // Atributos comuns
  late final String name;
  // late final int cost; tem que adicionar ainda
  late final String spriteFolder;
  
  /* Atributos de combate (temos que definir ainda)
  int? damage;
  double? range;
  double? attackSpeed;
  int? health;
  int? maxHealth; */ 

  DefenseActor({
    required this.gridPosition,
    required this.data,
    this.tileSize = 32,
  }) {
    name = data['name'] ?? 'Defesa';
    // cost = data['cost'] ?? 0;
    spriteFolder = data['spriteFolder'] ?? '';
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Carrega o sprite do personagem
    await loadSprite();
    
    // Define tamanho e posição
    size = Vector2.all(tileSize);
    position = Vector2(
      gridPosition.x * tileSize + (tileSize / 2),
      gridPosition.y * tileSize + (tileSize / 2),
    );
    anchor = Anchor.center;
  }

  /// Método abstrato - cada personagem implementa seu próprio carregamento de sprite
  Future<void> loadSprite();

  /// Método abstrato - cada personagem tem seu próprio comportamento de atualização
  void updateBehavior(double dt);

  @override
  void update(double dt) {
    super.update(dt);
    updateBehavior(dt);
  }

  /// Callback quando o personagem morre
  void onDeath() {
    removeFromParent();
  }

  /// Factory Method - Cria o personagem correto baseado no className
  static DefenseActor createFromData(
    Map<String, dynamic> data,
    Vector2 gridPosition,
  ) {
    final className = data['className'] as String?;
    
    switch (className) {
      case 'HeliceEolica':
        return HeliceEolica(data: data, gridPosition: gridPosition);
      case 'PainelSolar':
        return PainelSolar(data: data, gridPosition: gridPosition);
      case 'ArvoreProtetora':
        return ArvoreProtetora(data: data, gridPosition: gridPosition);
      case 'EcoPatrulha':
        return EcoPatrulha(data: data, gridPosition: gridPosition);
      case 'OnibusEletrico':
        return OnibusEletrico(data: data, gridPosition: gridPosition);
      default:
        throw Exception('Personagem desconhecido: $className');
    }
  }
}
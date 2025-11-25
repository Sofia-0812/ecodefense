import 'package:flame/components.dart';
import 'package:ecodefense/game/actors/enemy/chamine_poluente.dart';
import 'package:ecodefense/game/actors/enemy/machado_desmatador.dart';
import 'package:ecodefense/game/actors/enemy/carro_poluente.dart';
import 'package:ecodefense/game/actors/defense/defense_actors.dart';
import 'package:ecodefense/game/ecodefense.dart';
import 'package:ecodefense/game/components/health_bar.dart';

abstract class EnemyActor extends SpriteComponent with HasGameRef {

  final Vector2 gridPosition;
  final Map data;
  final double cellSize;
  final Vector2 gridOffsetTiles;
  final int lane;
  
  late final String name;
  late final String mainDefense;
  late final String spriteFolder;
  late final int id;
  
  late int health;
  late final int maxHealth;
  late final int attack;
  late final List<int> weakAgainst;
  late final double attackSpeed;
  late final double moveSpeed;
  
  bool isMoving = true;
  DefenseActor? targetDefense;
  double attackCooldown = 0;
  
  EnemyActor({
    required this.gridPosition,
    required this.data,
    required this.gridOffsetTiles,
    required this.lane,
    this.cellSize = 32 * 3,
  }) {
    name = data['name'] ?? 'Inimigo';
    mainDefense = data['main_defense'] ?? '';
    spriteFolder = data['spriteFolder'] ?? '';
    id = data['id'] ?? 0;

    final attributes = data['attributes'] as Map? ?? {};
    health = attributes['health'] ?? 100;
    maxHealth = health;
    attack = attributes['attack'] ?? 5;
    weakAgainst = List<int>.from(attributes['weakAgainst'] ?? []);
    attackSpeed = (attributes['attackSpeed'] ?? 1.0).toDouble();
    moveSpeed = (attributes['moveSpeed'] ?? 0.5).toDouble();
  }
  
  @override
  Future<void> onLoad() async{
    await super.onLoad();
    await loadSprite();
    
    //Posiciona o inimigo no final da raia
    position = Vector2(
      (gridOffsetTiles.x + gridPosition.x * 3 + 1.5) * (cellSize / 3),
      (gridOffsetTiles.y + gridPosition.y * 3 + 1.5) * (cellSize / 3),
    );
    anchor = Anchor.center;
    // Adiciona barra de vida centralizada acima da "cabeça" do inimigo.
    final healthBar = HealthBar(
      getCurrentHealth: () => health,
      getMaxHealth: () => maxHealth,
      barWidth: cellSize * 0.45,
      barHeight: 7,
      position: Vector2.zero(),
    );
    healthBar.anchor = Anchor.center;

    if (size.x > 0 && size.y > 0) {
      final double rightOffset = healthBar.size.x * 0.12; // pequeno deslocamento à direita
      // colado verticalmente, deslocado à direita e sobreposto alguns pixels
      healthBar.position = Vector2(rightOffset, -size.y / 2 - healthBar.size.y / 2 - -4);
    } else {
      healthBar.position = Vector2(healthBar.size.x * 0.12, -cellSize * 0.30 - 4);
    }

    add(healthBar);
  }
  
  Future<void> loadSprite();
  
  void updateBehavior(double dt);
  
  @override
  void update(double dt){

    super.update(dt);
    
    if(isMoving){
      position.x -= moveSpeed * cellSize * dt;
      
      // Verifica se o inimigo chegou no fim
      if(position.x < gridOffsetTiles.x * (cellSize / 3)){
        onReachEnd();
      }

    }else{
      attackCooldown -= dt;
      if(attackCooldown <= 0 && targetDefense != null){
        attackDefense();
        attackCooldown = attackSpeed;
      }
    }

    checkDefenseCollision();
    updateBehavior(dt);

  }
  
  void checkDefenseCollision(){

    if(parent == null){
      return;
    }
    
    final defenses = parent!.children.whereType<DefenseActor>();
    
    for(final defense in defenses){

      if (defense.gridPosition.y != gridPosition.y){
        continue;
      }
      
      final distance = (position - defense.position).length;
      if(distance < cellSize * 0.8){
        isMoving = false;
        targetDefense = defense;
        return;
      }

    }
    
    if(!isMoving && targetDefense != null){
      isMoving = true;
      targetDefense = null;
    }

  }
  
  void attackDefense(){

    if(targetDefense != null && targetDefense!.parent != null){
      // Aplica dano à defesa alvo
      targetDefense!.takeDamage(attack);

      // Se a defesa morreu (foi removida do parent ou health <= 0), volta a andar
      if(targetDefense!.parent == null || targetDefense!.health <= 0){
        isMoving = true;
        targetDefense = null;
      }

    }

  }
  
  void takeDamage(int damage, int attackerId){

    //Só recebe dano da sua fraquesa
    if(weakAgainst.contains(attackerId)){
      health -= damage;
    }
    
    if(health <= 0){
      health = 0;
      onDeath();
    }

  }
  
  void onDeath(){
    removeFromParent();
  }
  
  //Lógica de perder o jogo a combinar
  void onReachEnd(){
    // Notifica o jogo que um inimigo chegou ao fim
    try{
      if (gameRef is MyGame) {
        (gameRef as MyGame).onGameOver();
      }
    }catch(e){
      // se algo falhar, logamos e continuamos
      print('Erro ao notificar game over: $e');
    }

    removeFromParent();
  }
  
  static EnemyActor createFromData(
    Map data,
    Vector2 gridPosition,
    Vector2 gridOffsetTiles,
    int lane,
  ) {
    final className = data['className'] as String;
    
    switch (className) {
      case 'ChaminePoluente':
        return ChaminePoluente(
          data: data,
          gridPosition: gridPosition,
          gridOffsetTiles: gridOffsetTiles,
          lane: lane,
        );
      case 'MachadoDesmatador':
        return MachadoDesmatador(
          data: data,
          gridPosition: gridPosition,
          gridOffsetTiles: gridOffsetTiles,
          lane: lane,
        );
      case 'CarroPoluente':
        return CarroPoluente(
          data: data,
          gridPosition: gridPosition,
          gridOffsetTiles: gridOffsetTiles,
          lane: lane,
        );
      default:
        throw Exception('Inimigo desconhecido: $className');
    }
  }
  
}
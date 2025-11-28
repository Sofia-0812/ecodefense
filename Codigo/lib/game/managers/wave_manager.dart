import 'package:flame/components.dart';
import 'package:ecodefense/game/actors/enemy/enemy_actors.dart';

class EnemySpawn {
  final String type;
  final int lane;
  final double spawnTime;
  
  EnemySpawn({
    required this.type,
    required this.lane,
    required this.spawnTime,
  });
}

class Wave {
  final int waveNumber;
  final List<EnemySpawn> enemies;
  
  Wave({
    required this.waveNumber,
    required this.enemies,
  });
}

class WaveManager extends Component with HasGameRef {

  final List<Map<String, dynamic>> availableEnemies;
  final Vector2 gridOffsetTiles;
  final double cellSize;
  final int level;
  final List<dynamic> levelWavesData;

  List<Wave> waves = [];
  int currentWaveIndex = 0;
  int currentEnemyIndex = 0;
  double waveTimer = 0;
  bool waveActive = false;
  bool _victoryTriggered = false;
  
  WaveManager({
    required this.availableEnemies,
    required this.gridOffsetTiles,
    required this.level,
    required this.levelWavesData,
    this.cellSize = 32 * 3,
  });
  
  @override
  Future<void> onLoad() async{
    await super.onLoad();
    _loadWaves();
  }

  @override
  void update(double dt){
    super.update(dt);
    
    // Se não houver uma wave ativa e ainda existirem waves por iniciar,
    // nada a fazer. Porém, se todas as waves já foram processadas,
    // seguimos para checar condição de vitória abaixo.
    if (!waveActive && currentWaveIndex < waves.length) {
      return;
    }
    
    // Se não houver mais waves a serem processadas, não tentamos indexar
    // a lista `waves` (isso causava RangeError quando currentWaveIndex >= waves.length).
    if (currentWaveIndex < waves.length) {
      final currentWave = waves[currentWaveIndex];
      waveTimer += dt;

      while (currentEnemyIndex < currentWave.enemies.length) {
        final enemySpawn = currentWave.enemies[currentEnemyIndex];

        if (waveTimer >= enemySpawn.spawnTime) {
          _spawnEnemy(enemySpawn);
          currentEnemyIndex++;
        } else {
          break;
        }
      }

      if (currentEnemyIndex >= currentWave.enemies.length) {
        waveActive = false;
        currentWaveIndex++;
        currentEnemyIndex = 0;
        waveTimer = 0;

        print('Wave ${currentWave.waveNumber} completa!');

        Future.delayed(const Duration(seconds: 7), () {
          startNextWave();
        });
      }
    }

    // Quando todas as waves forem completadas e ainda não disparamos a vitória,
    // verificamos se não há EnemyActor vivos no jogo (contando recursivamente)
    // e então mostramos o overlay.
    if (isAllWavesComplete() && !_victoryTriggered) {
      // Adiar a checagem para a próxima microtask para garantir que removals
      // pendentes sejam processados e evitar modificações concorrentes na árvore.
      Future.microtask(() {
        final int enemyCount = _countEnemyActors(gameRef);
        print('Contagem de inimigos viva(s) ao final das waves: $enemyCount');
        if (enemyCount == 0 && !_victoryTriggered) {
          _victoryTriggered = true;
          print('Todas as waves completas e sem inimigos: disparando VITÓRIA');
          try {
            gameRef.pauseEngine();
          } catch (_) {}
          try {
            gameRef.overlays.add('victory');
          } catch (_) {}
        }
      });
    }
  }

  // Conta recursivamente todos os EnemyActor presentes no componente raiz
  int _countEnemyActors(Component root) {
    int count = 0;
    if (root is EnemyActor) count++;
    for (final child in root.children) {
      count += _countEnemyActors(child);
    }
    return count;
  }

  /// Verifica imediatamente se devemos disparar a vitória (usado quando um inimigo morre)
  void tryTriggerVictoryNow() {
    if (_victoryTriggered) return;
    if (!isAllWavesComplete()) return;
    // Executar a checagem na próxima microtask para evitar race conditions
    Future.microtask(() {
      final int enemyCount = _countEnemyActors(gameRef);
      print('tryTriggerVictoryNow -> inimigos vivos: $enemyCount');
      if (enemyCount == 0 && !_victoryTriggered) {
        _victoryTriggered = true;
        print('tryTriggerVictoryNow: disparando VITÓRIA');
        try {
          gameRef.pauseEngine();
        } catch (_) {}
        try {
          gameRef.overlays.add('victory');
        } catch (_) {}
      }
    });
  }
  
  void _loadWaves(){
    
    final currentLevelWaves = levelWavesData.firstWhere(
      (data) => data['level'] == level,
      orElse: () => null,
    );

    if(currentLevelWaves == null){
      print('Waves para level $level não encontradas!');
      return;
    }

    final wavesData = currentLevelWaves['waves'] as List;
    
    for(var waveData in wavesData){
      final enemiesData = waveData['enemies'] as List;
      
      List<EnemySpawn> enemies = enemiesData.map((enemyData){
        return EnemySpawn(
          type: enemyData['type'],
          lane: enemyData['lane'],
          spawnTime: enemyData['spawnTime'].toDouble(),
        );
      }).toList();
      
      waves.add(Wave(waveNumber: waveData['waveNumber'], enemies: enemies,));
    }

    print('${waves.length} waves carregadas para o level $level');

  }
  
  void startNextWave(){
    if(currentWaveIndex >= waves.length){
      print('Todas as waves completadas!');
      return;
    }
    
    waveActive = true;
    waveTimer = 0;
    currentEnemyIndex = 0;
    print('Iniciando wave ${waves[currentWaveIndex].waveNumber}');
  }
  
  void _spawnEnemy(EnemySpawn enemySpawn){
    final enemyData = availableEnemies.firstWhere(
      (enemy) => enemy['className'] == enemySpawn.type,
      orElse: () => <String, dynamic>{},
    );
    
    if(enemyData.isEmpty){
      print('Inimigo ${enemySpawn.type} não encontrado no JSON!');
      return;
    }
    
    final gridPosition = Vector2(9, enemySpawn.lane.toDouble());
    
    try{
      final enemy = EnemyActor.createFromData(
        enemyData,
        gridPosition,
        gridOffsetTiles,
        enemySpawn.lane,
      );
      
      parent?.add(enemy);
      print('Inimigo ${enemySpawn.type} spawnado na lane ${enemySpawn.lane}');
    }catch(e){
      print('Erro ao criar inimigo: $e');
    }
  }
  
  bool isAllWavesComplete(){
    return currentWaveIndex >= waves.length && !waveActive;
  }
  
  void reset(){
    currentWaveIndex = 0;
    currentEnemyIndex = 0;
    waveTimer = 0;
    waveActive = false;
    _victoryTriggered = false;
  }
  
}
import 'package:flame/components.dart';
import 'package:ecodefense/game/actors/enemy/enemy_actors.dart';
import 'dart:math';

/// Representa uma onda de inimigos
class EnemyWave {
  final String enemyType;
  final int count;
  final double interval;
  final List<int> lanes;
  
  EnemyWave({
    required this.enemyType,
    required this.count,
    required this.interval,
    required this.lanes,
  });
}

class WaveManager extends Component with HasGameRef {

  final List<Map<String, dynamic>> availableEnemies;
  final Vector2 gridOffsetTiles;
  final double cellSize;

  int level = 1;
  List<EnemyWave> waves = [];
  int currentWaveIndex = 0;
  int enemiesSpawned = 0;
  double spawnTimer = 0;
  bool waveActive = false;
  final Random random = Random();
  
  WaveManager({
    required this.availableEnemies,
    required this.gridOffsetTiles,
    this.cellSize = 32 * 3,
  });
  
  @override
  Future<void> onLoad() async{
    await super.onLoad();
    _createExampleWaves();
  }
  
  void _createExampleWaves(){

    if(level == 1){

      double interval = 4.5;

      for(int i = 0;i < 6;i++){

        String nome = 'ChaminePoluente';
        int count = Random().nextInt(8) + 2;

        if(interval > 2.0){
          interval -= 0.5;
        }

        waves.add(EnemyWave(enemyType: nome, count: count, interval: interval, lanes: [0, 1, 2, 3, 4]));

      }

    }else if(level == 2){

      double interval = 4.5;
      List<String> nomes = ['MachadoDesmatador', 'ChaminePoluente'];

      for(int i = 0;i < 6;i++){

        int aux = Random().nextInt(1);
        String nome = nomes.removeAt(aux);
        int count = Random().nextInt(8) + 2;

        if(interval > 2.0){
          interval -= 0.5;
        }

        waves.add(EnemyWave(enemyType: nome, count: count, interval: interval, lanes: [0, 1, 2, 3, 4]));

      }

    }else if(level == 3){

      double interval = 4.5;
      List<String> nomes = ['MachadoDesmatador', 'ChaminePoluente', 'CarroPoluente'];

      for(int i = 0;i < 6;i++){

        int aux = Random().nextInt(2);
        String nome = nomes.removeAt(aux);
        int count = Random().nextInt(8) + 2;

        if(interval > 2.0){
          interval -= 0.5;
        }

        waves.add(EnemyWave(enemyType: nome, count: count, interval: interval, lanes: [0, 1, 2, 3, 4]));

      }

    }

  }
  
  void loadWavesFromLevel(List<dynamic> wavesData){

    waves.clear();
    
    for(var waveData in wavesData){
      waves.add(EnemyWave(
        enemyType: waveData['enemyType'],
        count: waveData['count'],
        interval: waveData['interval'].toDouble(),
        lanes: List<int>.from(waveData['lanes']),
      ));
    }

  }
  
  void startNextWave(){
    if(currentWaveIndex >= waves.length){
      return;
    }
    
    waveActive = true;
    enemiesSpawned = 0;
    spawnTimer = 0;

  }
  
  @override
  void update(double dt){

    super.update(dt);
    
    if (!waveActive) return;
    if (currentWaveIndex >= waves.length) return;
    
    final currentWave = waves[currentWaveIndex];
    
    spawnTimer += dt;
    
    if(spawnTimer >= currentWave.interval && enemiesSpawned < currentWave.count){
      _spawnEnemy(currentWave);
      enemiesSpawned++;
      spawnTimer = 0;
    }
    
    if(enemiesSpawned >= currentWave.count){
      waveActive = false;
      currentWaveIndex++;

      Future.delayed(const Duration(seconds: 5), () {
        if(mounted as bool){
          startNextWave();
        }
      });

    }

  }
  
  void _spawnEnemy(EnemyWave wave){

    final lane = wave.lanes[random.nextInt(wave.lanes.length)];
    
    final enemyData = availableEnemies.firstWhere(
      (enemy) => enemy['className'] == wave.enemyType,
      orElse: () => <String, dynamic>{},
    );
    
    if(enemyData.isEmpty){
      print('Inimigo ${wave.enemyType} não encontrado no JSON!');
      return;
    }
    
    final gridPosition = Vector2(8, lane.toDouble());
    
    try {
      final enemy = EnemyActor.createFromData(
        enemyData,
        gridPosition,
        gridOffsetTiles,
        lane,
      );
      
      parent?.add(enemy);
      print('Inimigo ${wave.enemyType} spawnado na raia $lane');
    } catch (e) {
      print('Erro ao criar inimigo: $e');
    }
  }
  
  bool isAllWavesComplete(){
    return currentWaveIndex >= waves.length && !waveActive;
  }
  
  void reset(){
    currentWaveIndex = 0;
    enemiesSpawned = 0;
    spawnTimer = 0;
    waveActive = false;
  }
  
}
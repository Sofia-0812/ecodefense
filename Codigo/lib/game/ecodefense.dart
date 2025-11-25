import 'package:ecodefense/game/managers/music_manager.dart';
import 'package:ecodefense/game/managers/sun_manager.dart';
import 'package:ecodefense/game/managers/wave_manager.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:ecodefense/game/managers/grid_manager.dart';
import 'package:ecodefense/game/actors/defense/defense_actors.dart';

class MyGame extends FlameGame {
  
  late final TiledComponent mapa;
  late final GridManager gridManager;
  final int levelIndex;
  MusicManager musica = MusicManager();
  final ValueNotifier<int?> selectedDefenseNotifier = ValueNotifier<int?>(null);
  late final WaveManager waveManager;

  final ValueNotifier<int> moneyNotifier = ValueNotifier<int>(200);
  int availableMoney = 200; //valor inicial de dinheiro
  List<Map<String, dynamic>> availableEnemies = [];
  List<Map<String, dynamic>> currentLevelDefenses = [];
  List<Map<String, dynamic>> availableDefenses = [];
  List<dynamic> levelWavesData = [];
  int? selectedDefenseIndex; // Índice do personagem selecionado
  List<DefenseActor> placedDefenses = []; // Personagens já colocados no mapa

  MyGame({required this.levelIndex}); // Construtor recebe o levelIndex, para saber em que fase está
  
  @override
  Future<void> onLoad() async {

    await super.onLoad();
    mapa = await TiledComponent.load('mapaEcodefense.tmx', Vector2.all(32));
    add(mapa);

    musica.init();

    // Carrega as defesas e os inimigos
    await _loadLevelData();

    camera.viewfinder.visibleGameSize = Vector2(1280, 736);
    
    // Cria o GridManager para detectar cliques no grid
    gridManager = GridManager(
      onGridTap: _onGridCellTapped,
      gridSize: Vector2(40, 23), 
      tileSize: 32,
      gridOffsetTiles: Vector2(7, 4), // o canto superior esquerdo do grid (em tiles)
      cellTileSize: 3, // 3x3 tiles por célula
      cols: 9,
      rows: 5,
    );
    add(gridManager);

    waveManager = WaveManager(
      availableEnemies: availableEnemies,
      gridOffsetTiles: Vector2(7, 4),
      level: levelIndex,
      levelWavesData: levelWavesData
    );
    add(waveManager);

    overlays.add('character_selector');
    overlays.add('money_display');
    overlays.add('pause_button');
    overlays.add('quiz_button');

    musica.playMapMusic();

    SunManager sunManager = SunManager(
      onSunCollected: (value) {
        increaseMoney(value);
      },
      spawnInterval: 10.0,
      sunValue: 50,
      minX: 224,
      maxX: 1088,
      minY: 150,
      maxY: 600
    );
    add(sunManager);

    Future.delayed(const Duration(seconds: 10), () {
      print("#####################Chamando Wave!#####################");
      waveManager.startNextWave();
    });

  }

  void _onGridCellTapped(Vector2 gridPosition) {
    debugPrint('Grid clicado: $gridPosition');
    
    if (selectedDefenseIndex != null) {
      // Verifica se já existe um personagem nessa posição
      final hasDefenseAtPosition = placedDefenses.any(
        (defense) => defense.gridPosition == gridPosition,
      );
      
      if (!hasDefenseAtPosition) {
        _placeDefense(gridPosition);
        deselectDefense();
      } else {
        debugPrint('Já existe um personagem nessa posição!');
      }
    }
  }

  void _placeDefense(Vector2 gridPosition) {
    if (selectedDefenseIndex == null) return;
    
    final defenseData = availableDefenses[selectedDefenseIndex!];
    final int price = defenseData['attributes']['price'];
    
    try {
      // Usa o Factory Pattern para criar o personagem correto
      final defense = DefenseActor.createFromData(
        defenseData,
        gridPosition,
        Vector2(7, 4),
      );
    
      // Adiciona ao jogo
      add(defense);
      placedDefenses.add(defense);
      decreaseMoney(price);
    
      debugPrint('Personagem ${defenseData['name']} colocado em $gridPosition');

    } catch (e) {
      debugPrint('Erro ao criar personagem: $e');
    }
  }

  void selectDefense(int index) {
    selectedDefenseIndex = index;
    selectedDefenseNotifier.value = index; 
    debugPrint('Personagem selecionado: ${availableDefenses[index]['name']}');
  }

  void deselectDefense() {
    selectedDefenseIndex = null;
    selectedDefenseNotifier.value = null; 
    debugPrint('Personagem deselecionado');
  }

  Future<void> _loadLevelData() async {
     try {
      // Carrega o JSON
      final String jsonString = await rootBundle.loadString('assets/json/data.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      
      // Pega os dados das fases
      final levels = List<Map<String, dynamic>>.from(jsonData['levels']);
      final characters = List<Map<String, dynamic>>.from(jsonData['characters']);
      levelWavesData = jsonData['levelWaves'];
      
      // Encontra a fase atual
      final currentLevel = levels.firstWhere(
        (level) => level['id'] == levelIndex,
        orElse: () => <String, dynamic>{},
      );
      
      if (currentLevel.isEmpty) {
        debugPrint('Fase $levelIndex não encontrada!');
        return;
      }
      
      // Pega os IDs de personagens de todas as fases até a atual
      Set<int> allCharacterIds = {};
      for (var level in levels) {
        if (level['id'] <= levelIndex) {  // Fases anteriores + atual
          final ids = List<int>.from(level['characterIds']);
          allCharacterIds.addAll(ids);
        }
      }

      // Filtra apenas as defesas acumuladas até esta fase (para o widget de seleção)
      availableDefenses = characters.where((char) {
        return char['type'] == 'Defesa' && allCharacterIds.contains(char['id']);
      }).toList();

      availableEnemies = characters.where((char) {
        return char['type'] == 'Inimigo';
      }).toList();

    } catch (e) {
      debugPrint('Erro ao carregar dados da fase: $e');
    }
  }

  void increaseMoney(int i) {
    availableMoney += i;
    moneyNotifier.value = availableMoney; 
  }

  void decreaseMoney(int i) {
    availableMoney -= i;
    moneyNotifier.value = availableMoney; 
  }


}
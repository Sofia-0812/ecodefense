import 'package:ecodefense/game/managers/music_manager.dart';
import 'package:ecodefense/game/models/enemy_data.dart';
import 'package:ecodefense/game/models/hero_data.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:ecodefense/game/managers/grid_manager.dart';
import 'package:ecodefense/game/actors/defense_actors.dart';

class MyGame extends FlameGame {
  
  late final TiledComponent mapa;
  late final GridManager gridManager;
  final int levelIndex;
  MusicManager musica = MusicManager();

  //É bom os dados da fase serem carregados todos de uma vez aqui
  List<HeroData> heroesData = [];
  List<EnemyData> enemiesData = [];
  //int startingMoney = 0;
  //Por enquanto, vamos só pegar do json de simulação as imagens dos personagens para a 
  //aparecer em character_selector
  List<Map<String, dynamic>> availableDefenses = [];
  int? selectedDefenseIndex; // Índice do personagem selecionado
  List<DefenseActor> placedDefenses = []; // Personagens já colocados no mapa

  MyGame({required this.levelIndex}); // Construtor recebe o levelIndex, para saber em que fase está
  
  @override
  Future<void> onLoad() async {

    await super.onLoad();
    mapa = await TiledComponent.load('mapaEcodefense.tmx', Vector2.all(32));
    add(mapa);
  
    heroesData = await _loadHeroes();
    enemiesData = await _loadEnemies();

    musica.init();

    // Por enquanto só carregar as defesas disponíveis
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


    overlays.add('character_selector');
    overlays.add('money_display');
    overlays.add('pause_button');

    musica.playMapMusic();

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
      } else {
        debugPrint('Já existe um personagem nessa posição!');
      }
    }
  }

  void _placeDefense(Vector2 gridPosition) {
    if (selectedDefenseIndex == null) return;
    
    final defenseData = availableDefenses[selectedDefenseIndex!];
    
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
    
      debugPrint('Personagem ${defenseData['name']} colocado em $gridPosition');
    
      selectedDefenseIndex = null;
    } catch (e) {
      debugPrint('Erro ao criar personagem: $e');
    }
  }

  void selectDefense(int index) {
    selectedDefenseIndex = index;
    final defenseName = availableDefenses[index]['name'];
    debugPrint('Personagem selecionado: $defenseName');
  }

  void deselectDefense() {
    selectedDefenseIndex = null;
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
    
      // Filtra apenas as defesas acumuladas até esta fase
      availableDefenses = characters.where((char) {
        return char['type'] == 'Defesa' && allCharacterIds.contains(char['id']);
      }).toList();

    } catch (e) {
      debugPrint('Erro ao carregar dados da fase: $e');
    }
  }

  Future<List<HeroData>> _loadHeroes() async{
    final String jsonString = await rootBundle.loadString('assets/json/heroes.json');
    final List<dynamic> data = json.decode(jsonString);
    return data.map((json) => HeroData.fromJson(json)).toList();
  }

  Future<List<EnemyData>> _loadEnemies() async{
    final String jsonString = await rootBundle.loadString('assets/json/enemies.json');
    final List<dynamic> data = json.decode(jsonString);
    return data.map((json) => EnemyData.fromJson(json)).toList();
  }

}
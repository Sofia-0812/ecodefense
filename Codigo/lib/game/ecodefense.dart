//import 'package:ecodefense/game/managers/music_manager.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

class MyGame extends FlameGame {
  
  late final TiledComponent mapa;
  final int levelIndex;

  //É bom os dados da fase serem carregados todos de uma vez aqui
  //List<Character> availableDefenses = [];
  //List<EnemyWave> enemyWaves = [];
  //int startingMoney = 0;
  //Por enquanto, vamos só pegar do json de simulação as imagens dos personagens para a 
  //aparecer em character_selector
  List<Map<String, dynamic>> availableDefenses = [];
  // Defesas desbloqueadas especificamente NA fase atual (não inclui fases anteriores)
  List<Map<String, dynamic>> currentLevelDefenses = [];

  MyGame({required this.levelIndex}); // Construtor recebe o levelIndex, para saber em que fase está
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    mapa = await TiledComponent.load('mapaEcodefense.tmx', Vector2.all(32));
    add(mapa);
  

    // Por enquanto só carregar as defesas disponíveis
    await _loadLevelData();

    camera.viewfinder.visibleGameSize = Vector2(1280, 736);

    overlays.add('character_selector');
    overlays.add('money_display');
    overlays.add('pause_button');
    overlays.add('quiz_button');

    //MusicManager().playMapMusic();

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

      // Filtra apenas as defesas acumuladas até esta fase (para o widget de seleção)
      availableDefenses = characters.where((char) {
        return char['type'] == 'Defesa' && allCharacterIds.contains(char['id']);
      }).toList();

      // Filtra apenas as defesas DESBLOQUEADAS NA FASE ATUAL (somente IDs listados na fase atual)
      final currentLevelIds = List<int>.from(currentLevel['characterIds'] ?? <int>[]);
      currentLevelDefenses = characters.where((char) {
        return char['type'] == 'Defesa' && currentLevelIds.contains(char['id']);
      }).toList();

    } catch (e) {
      debugPrint('Erro ao carregar dados da fase: $e');
    }
  }
}
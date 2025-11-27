import 'package:ecodefense/game/managers/music_manager.dart';
import 'package:ecodefense/game/managers/sun_manager.dart';
import 'package:ecodefense/game/managers/wave_manager.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:ecodefense/game/managers/grid_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ecodefense/game/actors/defense/defense_actors.dart';
import 'package:ecodefense/progression_graph.dart';

class MyGame extends FlameGame {
  
  late TiledComponent mapa;
  late GridManager gridManager;
  final int levelIndex;
  final ProgressionGraph graph;
  late MusicManager musica = MusicManager();
  final ValueNotifier<int?> selectedDefenseNotifier = ValueNotifier<int?>(null);
  late WaveManager waveManager;
  late SunManager sunManager;

  // O valor aqui é provisório, será sobrescrito no _loadLevelData
  final ValueNotifier<int> moneyNotifier = ValueNotifier<int>(0);
  int availableMoney = 0;

  List<Map<String, dynamic>> availableEnemies = [];
  List<Map<String, dynamic>> currentLevelDefenses = [];
  List<Map<String, dynamic>> availableDefenses = [];
  List<dynamic> levelWavesData = [];
  int? selectedDefenseIndex;
  List<DefenseActor> placedDefenses = [];

  MyGame({required this.levelIndex, required this.graph});

  @override
  Future<void> onLoad() async {
    debugPrint('Inicializando jogo!');
    await super.onLoad();
    _initializeGame();
  }

  Future<void> _initializeGame() async {
    mapa = await TiledComponent.load('mapaEcodefense.tmx', Vector2.all(32));
    add(mapa);
    camera.viewfinder.visibleGameSize = Vector2(1280, 736);
    musica.init();

    // Carrega as defesas, inimigos e o dinheiro inicial
    await _loadLevelData();
    
    // Cria o GridManager para detectar cliques no grid
    gridManager = GridManager(
      onGridTap: _onGridCellTapped,
      gridSize: Vector2(40, 23),
      tileSize: 32,
      gridOffsetTiles: Vector2(7, 4),
      cellTileSize: 3,
      cols: 9,
      rows: 5,
    );
    add(gridManager);

    waveManager = WaveManager(
      availableEnemies: availableEnemies,
      gridOffsetTiles: Vector2(7, 4),
      level: levelIndex,
      levelWavesData: levelWavesData,
    );
    add(waveManager);

    overlays.add('character_selector');
    overlays.add('money_display');
    overlays.add('pause_button');
    overlays.add('quiz_button');

    musica.playMapMusic();

    sunManager = SunManager(
      onSunCollected: (value) {
        increaseMoney(value);
      },
      spawnInterval: 10.0,
      sunValue: 50,
      minX: 224,
      maxX: 1088,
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

    // Verifica se tem dinheiro suficiente antes de tentar colocar
    if (availableMoney < price) {
      debugPrint('Dinheiro insuficiente!');
      return;
    }

    try {
      final defense = DefenseActor.createFromData(
        defenseData,
        gridPosition,
        Vector2(7, 4),
      );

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
      final String jsonString = await rootBundle.loadString(
        'assets/json/data.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Pega os dados das waves das fases 
      final characters = List<Map<String, dynamic>>.from(
        jsonData['characters'],
      );
      levelWavesData = jsonData['levels'];

      // Procura na lista de levels o objeto que corresponde ao levelIndex atual
      final currentLevelInfo = levelWavesData.firstWhere(
        (lvl) => lvl['level'] == levelIndex,
        orElse: () => null,
      );

      if (currentLevelInfo != null) {
        // Pega o startingMoney (se não existir, usa 250 como fallback de segurança)
        int startMoney = currentLevelInfo['startingMoney'] ?? 250;

        // Atualiza as variáveis de estado
        availableMoney = startMoney;
        moneyNotifier.value = startMoney;
        debugPrint(
          'Fase $levelIndex carregada. Dinheiro inicial: $availableMoney',
        );
      }
      // Busca o nó do nível atual no grafo
      final levelNode = graph.findLevel(levelIndex);

      if (levelNode == null) {
        debugPrint('Fase $levelIndex não encontrada no grafo!');
        return;
      }

      // Pega todos os IDs de personagens disponíveis até este nível usando o grafo
      Set<int> allCharacterIds = graph.getUnlockedCharacters(levelIndex);

      // Filtra apenas as defesas acumuladas até esta fase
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

  void onGameOver() {
    debugPrint('Jogo terminado: inimigo chegou ao fim');
    musica.stop();
    pauseEngine();
    try {
      overlays.add('game_over');
    } catch (_) {}
  }

  /// Marca o próximo nível como desbloqueado quando o jogador vence este nível.
  Future<void> onVictory() async {
    final int nextLevel = levelIndex + 1;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        final prefs = await SharedPreferences.getInstance();
        final int current = prefs.getInt('lastLevelReached') ?? 1;
        if (nextLevel > current) {
          await prefs.setInt('lastLevelReached', nextLevel);
          debugPrint('Progresso atualizado no SharedPrefs: $nextLevel');
        }
        return;
      }

      final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final doc = await docRef.get();
      final int current = (doc.exists && doc.data()!.containsKey('lastLevelReached')) ? doc['lastLevelReached'] as int : 1;
      if (nextLevel > current) {
        await docRef.set({
          'lastLevelReached': nextLevel,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        debugPrint('Progresso atualizado no Firebase: $nextLevel');
      }
    } catch (e) {
      debugPrint('Erro ao atualizar progresso na vitória: $e');
    }
  }
}

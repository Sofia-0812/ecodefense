import 'package:flutter/material.dart';
import 'package:scroll_snap_list/scroll_snap_list.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../routes/routes.dart';
import 'package:provider/provider.dart';
import 'package:ecodefense/progression_graph.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  _LevelScreenState createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  List<Map<String, dynamic>> _levelsData = [];
  bool _isLoading = true;

  final ValueNotifier<int> _focusedIndex = ValueNotifier<int>(0);
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int? _initialLevelId; // recebido via argumentos de rota

  int _lastLevelReached = 0;
  Set<int> _availableLevelIds = {};
  bool _isUsingSharedPrefs = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Tenta ler o argumento passado pela rota (nível jogado recentemente)
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int) {
      _initialLevelId = args;
    }
  }

  Future<void> _loadData() async {
    try {
      // Carrega o JSON
      final String jsonString = await rootBundle.loadString(
        'assets/json/data.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Carrega o progresso do usuário do Firebase
      await _loadUserProgress();

      // Pega o grafo do Provider
      final graph = context.read<ProgressionGraph>();

      // Usa o método do grafo para calcular os níveis disponíveis
      _availableLevelIds = graph.getUnlockedLevels(_lastLevelReached);

      // Se nenhum nível foi completado ainda, apenas o nível 1 está disponível
      if (_lastLevelReached == 0) {
        print("nenhum completo");
        _availableLevelIds = {1};
      }

      debugPrint('Níveis disponíveis: $_availableLevelIds');
      debugPrint('Usando SharedPreferences: $_isUsingSharedPrefs');

      // Processa os dados dos níveis - pega apenas o ID e a imagem
      final allLevels = List<Map<String, dynamic>>.from(jsonData['levels']);

      setState(() {
        _levelsData = allLevels.map((level) {
          final levelId = level['level'] as int;
          return {
            'id': levelId,
            'level': levelId,
            'image': level['image'] as String, // Usa apenas o atributo image
            'isUnlocked': _availableLevelIds.contains(levelId),
          };
        }).toList();

        // Se recebemos um nível inicial, foca nele (se existir)
        if (_initialLevelId != null) {
          final idx = _levelsData.indexWhere((l) => l['id'] == _initialLevelId);
          if (idx != -1) {
            // atualiza o focused index para destacar o cartão correspondente
            _focusedIndex.value = idx;
          }
        }

        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar dados: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadUserProgress() async {
    final user = _auth.currentUser;
    if (user == null) {
      // Usuário não logado, usa SharedPreferences
      debugPrint('Usuário não logado, usando SharedPreferences');
      _isUsingSharedPrefs = true;
      final prefs = await SharedPreferences.getInstance();
      _lastLevelReached = prefs.getInt('lastLevelReached') ?? 1;
      debugPrint('Último nível alcançado (SharedPrefs): $_lastLevelReached');
      return;
    }

    // Usuário logado, usa Firebase
    _isUsingSharedPrefs = false;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists && doc.data()!.containsKey('lastLevelReached')) {
      _lastLevelReached = doc['lastLevelReached'] as int;
    }
  }

  Future<void> _updateUserProgress(int levelId) async {
    if (levelId > _lastLevelReached && levelId <=3) {
      _lastLevelReached = levelId;

      if (_isUsingSharedPrefs) {
        // Atualiza no SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('lastLevelReached', _lastLevelReached);
        debugPrint('Progresso atualizado no SharedPrefs: $_lastLevelReached');
      } else {
        // Atualiza no Firebase
        final user = _auth.currentUser;
        if (user != null) {
          try {
            await _firestore.collection('users').doc(user.uid).set({
              'lastLevelReached': _lastLevelReached,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
            debugPrint('Progresso atualizado no Firebase: $_lastLevelReached');
          } catch (e) {
            debugPrint('Erro ao atualizar Firebase: $e');
          }
        }
      }

      // Atualiza a UI
      setState(() {
        for (var level in _levelsData) {
          level['isUnlocked'] = level['id'] <= _lastLevelReached;
        }
      });
    }
  }

  @override
  void dispose() {
    _focusedIndex.dispose();
    super.dispose();
  }

  Widget _buildItemList(BuildContext context, int index) {
    final levelData = _levelsData[index];
    final bool isUnlocked = levelData['isUnlocked'];
    final String imagePath = levelData['image'] as String;

    return RepaintBoundary(
      child: SizedBox(
        width: 180,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Card principal
            Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 190, 135, 93),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color.fromARGB(255, 137, 83, 41),
                  width: 3,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              width: 150,
              height: 200,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    'Fase ${levelData['id']}',
                    style: TextStyle(
                      fontFamily: 'VT323',
                      color: isUnlocked ? Colors.white : Colors.white70,
                      fontSize: 26,
                    ),
                  ),
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: isUnlocked
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              imagePath,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon(Icons.lock, color: Colors.white, size: 32),
                  ),
                  SizedBox(
                    width: 120,
                    height: 40,
                    child: ElevatedButton(
                      onPressed: isUnlocked
                          ? () {
                              Navigator.pushNamed(
                                context,
                                Routes.characters,
                                arguments: levelData['id'] - 1,
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isUnlocked
                            ? const Color.fromARGB(255, 75, 113, 57)
                            : const Color.fromARGB(255, 146, 144, 144),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Personagens',
                          style: TextStyle(
                            fontFamily: 'VT323',
                            color: isUnlocked ? Colors.white : Colors.white54,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            // Botão jogar sobreposto
            Transform.translate(
              offset: const Offset(0, -12),
              child: ValueListenableBuilder<int>(
                valueListenable: _focusedIndex,
                builder: (context, focusedIndex, child) {
                  final bool isFocused = focusedIndex == index;
                  return AnimatedOpacity(
                    duration: const Duration(milliseconds: 120),
                    opacity: isFocused ? 1.0 : 0.0,
                    child: SizedBox(
                      height: 35,
                      width: 82,
                      child: isUnlocked
                          ? ElevatedButton(
                              onPressed: isFocused
                                  ? () {
                                      Navigator.pushNamed(
                                        context,
                                        Routes.jogo,
                                        arguments: levelData['id'],
                                      );
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  129,
                                  193,
                                  97,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                elevation: 4,
                              ),
                              child: const Text(
                                'Jogar',
                                style: TextStyle(
                                  fontFamily: 'VT323',
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 201, 60, 60),
                                borderRadius: BorderRadius.circular(5),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                    offset: Offset(2, 2),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.lock,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 5),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                // Lista principal
                Column(
                  children: [
                    Expanded(
                      child: ScrollSnapList(
                        itemBuilder: _buildItemList,
                        itemSize: 180,
                        dynamicItemSize: true,
                        onItemFocus: (index) {
                          _focusedIndex.value = index;
                        },
                        itemCount: _levelsData.length,
                      ),
                    ),
                  ],
                ),

                // Botão voltar
                Positioned(
                  top: 8,
                  left: 8,
                  child: GestureDetector(
                    onTap: () => Navigator.popUntil(
                      context,
                      (route) => route.isFirst,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 184, 129, 88),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color.fromARGB(255, 137, 83, 41),
                          width: 2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

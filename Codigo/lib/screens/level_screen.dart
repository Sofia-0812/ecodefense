import 'package:flutter/material.dart';
import 'package:scroll_snap_list/scroll_snap_list.dart';
import 'dart:convert';
import '../routes/routes.dart'; 
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/services.dart' show rootBundle;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../routes/routes.dart'; 

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  _LevelScreenState createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  
  List<Map<String, dynamic>> _levelsData = [];
  bool _isLoading = true;

  // ValueNotifier para atualizar o botão abaixo do card
  List<Map<String, dynamic>> _levelsData = [];
  bool _isLoading = true;

  final ValueNotifier<int> _focusedIndex = ValueNotifier<int>(0);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int _lastLevelReached = 1; // Todas as fases começam desbloqueadas até esta fase

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/json/data.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Carrega progresso do Firestore
      await _loadUserProgress();

      setState(() {
        _levelsData = List<Map<String, dynamic>>.from(jsonData['levels']);
        // Atualiza isUnlocked de acordo com o progresso
        for (var level in _levelsData) {
          level['isUnlocked'] = level['id'] <= _lastLevelReached;
        }
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar JSON: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadUserProgress() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists && doc.data()!.containsKey('lastLevelReached')) {
      _lastLevelReached = doc['lastLevelReached'] as int;
    }
  }

  Future<void> _updateUserProgress(int levelId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    if (levelId > _lastLevelReached) {
      _lastLevelReached = levelId;
      await _firestore.collection('users').doc(user.uid).set({
        'lastLevelReached': _lastLevelReached,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      setState(() {
        for (var level in _levelsData) {
          level['isUnlocked'] = level['id'] <= _lastLevelReached;
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/json/data.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      
      setState(() {
        _levelsData = List<Map<String, dynamic>>.from(jsonData['levels']);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar JSON: $e');
      setState(() {
        _isLoading = false;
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
    
    // Acessa o caminho da imagem 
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
                      color: Colors.black26, blurRadius: 6, offset: Offset(2, 2))
                ],
              ),
              width: 150,
              height: 200,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(height: 3, width: 40),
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
                              imagePath,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon( // Se tiver bloqueado, deixar o ícone de cadeado ao invés da imagem
                        : const Icon(
                            Icons.lock,
                            color: Colors.white,
                            size: 32,
                          ),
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
                      : null, // null desabilita o botão
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isUnlocked
                                ? const Color.fromARGB(255, 75, 113, 57)
                                : const Color.fromARGB(255, 146, 144, 144), // Cinza quando bloqueado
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
                  const SizedBox(height: 8, width: 40),
                ],
              ),
            ),

            // Botão jogar (liberado) ou cadeado (bloqueado) sobreposto na parte inferior do card
            Transform.translate( 
              offset: const Offset(0, -12), // Move o botão para cima, sobrepondos o card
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
                              ? ElevatedButton( // Se a fase estiver desbloqueada é um botão verde para jogar
                                  onPressed: isFocused 
                                  ? () {
                                      Navigator.pushNamed(
                                        context,
                                        Routes.jogo,
                                        arguments: levelData['id'], 
                      child: isUnlocked
                          ? ElevatedButton(
                              onPressed: isFocused
                                  ? () async {
                                      // Atualiza progresso ao jogar
                                      await _updateUserProgress(levelData['id']);
                                      Navigator.pushNamed(
                                        context,
                                        Routes.jogo,
                                        arguments: levelData['id'],
                                      );
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color.fromARGB(255, 129, 193, 97),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                    ),
                  );
                },
              ), 
            ), 
            const SizedBox(height: 5), // Espaço extra para o botão sobreposto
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
                                  )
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
                // Conteúdo principal de Cards com ScrollSnapList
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
                    onTap: () => Navigator.pop(context),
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
                              offset: Offset(2, 2))
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 28),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

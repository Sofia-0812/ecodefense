import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../progression_graph.dart';
import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import '../tts_service.dart';

class CharactersScreen extends StatefulWidget {
  const CharactersScreen({Key? key}) : super(key: key);

  @override
  _CharactersScreenState createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  PageController? _pageController;
  int _currentPage = 0;
  int? _selectedCharacterId;
  bool _isInitialized = false;

  List<Map<String, dynamic>> _availableLevels = [];
  List<Map<String, dynamic>> _characters = [];
  bool _isLoading = true;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int _lastLevelReached = 0;

  late TtsService _tts;
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isSpeaking = false;
  int? _currentSpeakingCharacterId;

  String? _speakingType;

  @override
  void initState() {
    super.initState();

    _tts = TtsService("sk");

    // Detectar quando o áudio termina
    _audioPlayer.onPlayerComplete.listen((event) {
      setState(() {
        _isSpeaking = false;
        _currentSpeakingCharacterId = null;
      });
    });

    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Carrega o progresso do usuário
      await _loadUserProgress();

      // Carrega o JSON
      final String jsonString = await rootBundle.loadString(
        'assets/json/data.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Pega o grafo do Provider
      final graph = context.read<ProgressionGraph>();

      // Calcula os níveis disponíveis baseado no progresso
      Set<int> availableLevelIds = graph.getUnlockedLevels(_lastLevelReached);

      // Se nenhum nível foi completado, só o nível 1 está disponível
      if (_lastLevelReached == 0) {
        print("nenhum encontrado");
        availableLevelIds = {1};
      }

      // Carrega todos os personagens
      _characters = List<Map<String, dynamic>>.from(jsonData['characters']);

      // Para cada nível disponível, pega os personagens desbloqueados por ele
      _availableLevels = [];

      for (var levelId in availableLevelIds.toList()..sort()) {
        // Busca os personagens desbloqueados diretamente por este nível usando o grafo
        Set<int> characterIds = graph.getCharactersUnlockedByLevel(levelId);

        _availableLevels.add({
          'id': levelId,
          'level': levelId,
          'characterIds': characterIds.toList(),
        });

        debugPrint('Nível $levelId - Personagens desbloqueados: $characterIds');
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar dados: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadUserProgress() async {
    final user = _auth.currentUser;
    if (user == null) {
      // Usuário não logado, usa SharedPreferences
      debugPrint('Usuário não logado, usando SharedPreferences');
      final prefs = await SharedPreferences.getInstance();
      _lastLevelReached = prefs.getInt('lastLevelReached') ?? 1;
      debugPrint('Último nível alcançado (SharedPrefs): $_lastLevelReached');
      return;
    }

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists && doc.data()!.containsKey('lastLevelReached')) {
      _lastLevelReached = doc['lastLevelReached'] as int;
    }
  }

Future<void> falarTexto(String texto, int characterId, String type) async {
  print("[falarTexto] Personagem: $characterId | Tipo: $type");
  print("[falarTexto] Texto: $texto");

  await pararFala();

  print("[falarTexto] Solicitando TTS... Plataforma = ${kIsWeb ? "WEB" : "MOBILE"}");

  Uint8List? audioBytes;

  if (kIsWeb) {
    audioBytes = await _tts.synthesizeWeb(texto);
  } else {
    audioBytes = await _tts.synthesizeMobile(texto);
  }

  if (audioBytes == null) {
    print("[falarTexto] Falha ao gerar áudio — audioBytes == null");
    return;
  }

  print("[falarTexto] Bytes recebidos: ${audioBytes.length}");
  print("[falarTexto] Enviando para AudioPlayer...");

  setState(() {
    _isSpeaking = true;
    _currentSpeakingCharacterId = characterId;
    _speakingType = type;
  });

  try {
    await _audioPlayer.play(BytesSource(audioBytes));
    print("[falarTexto] Reprodução iniciada");
  } catch (e) {
    print("[falarTexto] Erro ao tocar áudio: $e");
  }

  _audioPlayer.onPlayerComplete.listen((_) {
    print("[falarTexto] Reprodução finalizada");
    setState(() {
      _isSpeaking = false;
      _currentSpeakingCharacterId = null;
      _speakingType = null;
    });
  });
}


Future<void> pararFala() async {
  await _audioPlayer.stop();
  setState(() {
    _isSpeaking = false;
    _currentSpeakingCharacterId = null;
    _speakingType = null;
  });
}


  List<Map<String, dynamic>> getCharactersByLevel(int levelId) {
    try {
      final level = _availableLevels.firstWhere((l) => l['id'] == levelId);
      final List<dynamic> characterIds = level['characterIds'];
      return _characters
          .where((char) => characterIds.contains(char['id']))
          .toList();
    } catch (e) {
      debugPrint('Erro ao buscar personagens do nível $levelId: $e');
      return [];
    }
  }

  Map<String, dynamic>? getCharacterById(int id) {
    try {
      return _characters.firstWhere((character) => character['id'] == id);
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose(); // Libera o player
    super.dispose();
  }

  Widget buildCharacterListItem(Map<String, dynamic> character) {
    bool isSelected = _selectedCharacterId == character['id'];
    final String imagePath = character['image'] as String;

    return GestureDetector(
      onTap: () async {
        // 🔇 Para a fala ao trocar de personagem
        if (_selectedCharacterId != character['id']) {
          await pararFala();
        }

        setState(() {
          _selectedCharacterId = character['id'];
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 190, 135, 93),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Colors.yellow
                : const Color.fromARGB(255, 137, 83, 41),
            width: isSelected ? 3 : 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  imagePath,
                  width: 50,
                  height: 50,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint(
                      'Erro ao carregar imagem do personagem na lista: $imagePath',
                    );
                    return const Icon(
                      Icons.warning_amber,
                      color: Colors.white,
                      size: 30,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                character['name'],
                style: const TextStyle(
                  fontFamily: 'VT323',
                  color: Colors.white,
                  fontSize: 18,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLevelPage(int levelId) {
    List<Map<String, dynamic>> personagens = getCharactersByLevel(levelId);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: 16.0,
            left: 16.0,
            right: 16.0,
            bottom: 8.0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Opacity(
                opacity: _currentPage > 0 ? 1.0 : 0.0,
                child: GestureDetector(
                  onTap: () {
                    if (_currentPage > 0) {
                      _pageController?.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
              ),
              Text(
                'Fase $levelId',
                style: const TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 32,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 4),
                      blurRadius: 12,
                      color: Colors.black45,
                    ),
                  ],
                ),
              ),
              Opacity(
                opacity: _currentPage < _availableLevels.length - 1 ? 1.0 : 0.0,
                child: GestureDetector(
                  onTap: () {
                    if (_currentPage < _availableLevels.length - 1) {
                      _pageController?.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: personagens.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum personagem nesta fase',
                    style: TextStyle(
                      fontFamily: 'VT323',
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: personagens.length,
                  itemBuilder: (context, index) {
                    return buildCharacterListItem(personagens[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget buildCharacterDetailCard() {
    const Color cardBgColor = Color.fromARGB(255, 137, 83, 41);
    const Color cardBorderColor = Color.fromARGB(255, 70, 42, 21);
    const Color descriptionBgColor = Color.fromARGB(255, 220, 200, 170);
    const Color descriptionTextColor = Color.fromARGB(255, 50, 30, 15);

    if (_selectedCharacterId == null) {
      return _buildEmptyCard(
        cardBgColor,
        cardBorderColor,
        'Selecione um personagem',
      );
    }

    final character = getCharacterById(_selectedCharacterId!);
    if (character == null) {
      return _buildEmptyCard(
        cardBgColor,
        cardBorderColor,
        'Personagem não encontrado',
      );
    }

    final String imagePath = character['image'] as String;

    return Container(
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cardBorderColor, width: 7),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 10,
            offset: Offset(5, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabeçalho com imagem e nome
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: descriptionBgColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cardBorderColor, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black45,
                        blurRadius: 4,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(
                      imagePath,
                      width: 80,
                      height: 80,
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint(
                          'Erro ao carregar imagem do personagem no detalhe: $imagePath',
                        );
                        return const Icon(
                          Icons.warning_amber,
                          color: Colors.black,
                          size: 35,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              character['name'],
                              style: const TextStyle(
                                fontFamily: 'VT323',
                                fontSize: 28,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: Icon(
                                (_isSpeaking &&
                                  _currentSpeakingCharacterId ==  character['id'] && 
                                   _speakingType == 'name')
                                    ? Icons.volume_off
                                    : Icons.volume_up,
                                color: const Color.fromARGB(255, 70, 42, 21),
                              ),
                              onPressed: () {
                                if (_isSpeaking &&
                                    _currentSpeakingCharacterId ==
                                        character['id'] && 
                                  _speakingType == 'name') {
                                  pararFala();
                                } else {
                                  falarTexto(character['name'], character['id'], 'name');
                                }
                              },
                              tooltip: 'Ouvir nome',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        character['type'],
                        style: TextStyle(
                          fontFamily: 'VT323',
                          fontSize: 20,
                          color: character['type'] == 'Inimigo'
                              ? const Color(0xFFFF6B6B)
                              : const Color(0xFF4ADE80),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Descrição + botão de fala
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              decoration: BoxDecoration(
                color: descriptionBgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: cardBorderColor, width: 2),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Descrição:',
                          style: TextStyle(
                            fontFamily: 'VT323',
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: descriptionTextColor,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            (_isSpeaking && 
                            _currentSpeakingCharacterId == character['id'] && 
                            _speakingType == 'description') 
                              ? Icons.volume_off 
                              : Icons.volume_up,
                            color: const Color.fromARGB(255, 70, 42, 21),
                          ),
                          onPressed: () {
                            if (_isSpeaking && 
                                _currentSpeakingCharacterId == character['id'] &&
                                _speakingType == 'description') {
                              pararFala();
                            } else {
                              // Passa 'description' como tipo
                              falarTexto(character['description'], character['id'], 'description');
                            }
                          },
                        ),
                      ],
                    ),

                    Text(
                      character['description'],
                      textAlign: TextAlign.justify,
                      style: const TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 16,
                        color: descriptionTextColor,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(Color bg, Color border, String text) {
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 7),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 10,
            offset: Offset(5, 5),
          ),
        ],
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'VT323',
            fontSize: 24,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color.fromARGB(255, 146, 204, 220),
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (_availableLevels.isEmpty) {
      return const Scaffold(
        backgroundColor: Color.fromARGB(255, 146, 204, 220),
        body: Center(
          child: Text(
            'Nenhum level desbloqueado',
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 24,
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    final initialLevelIndex =
        ModalRoute.of(context)?.settings.arguments as int? ?? 0;

    if (!_isInitialized) {
      _currentPage = initialLevelIndex.clamp(0, _availableLevels.length - 1);
      _pageController = PageController(initialPage: _currentPage);
      final initialCharacters = getCharactersByLevel(
        _availableLevels[_currentPage]['id'],
      );
      if (initialCharacters.isNotEmpty) {
        _selectedCharacterId = initialCharacters.first['id'];
      }
      _isInitialized = true;
    }

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      body: Stack(
        children: [
          SafeArea(
            child: Row(
              children: [
                Expanded(
                  flex: 8,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(8, 50, 8, 8),
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) async {
                        // para fala ao mudar de fase
                        await pararFala();

                        setState(() {
                          _currentPage = index;
                          final newLevelCharacters = getCharactersByLevel(
                            _availableLevels[index]['id'],
                          );
                          if (newLevelCharacters.isNotEmpty) {
                            _selectedCharacterId =
                                newLevelCharacters.first['id'];
                          } else {
                            _selectedCharacterId = null;
                          }
                        });
                      },
                      itemCount: _availableLevels.length,
                      itemBuilder: (context, index) {
                        return buildLevelPage(_availableLevels[index]['id']);
                      },
                    ),
                  ),
                ),
                Expanded(
                  flex: 7,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    child: buildCharacterDetailCard(),
                  ),
                ),
              ],
            ),
          ),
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

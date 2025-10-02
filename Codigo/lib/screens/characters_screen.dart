import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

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
  
  List<Map<String, dynamic>> _levels = [];
  List<Map<String, dynamic>> _characters = [];
  bool _isLoading = true;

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
        _levels = List<Map<String, dynamic>>.from(jsonData['levels']);
        _characters = List<Map<String, dynamic>>.from(jsonData['characters']);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar JSON: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Retorna apenas os levels desbloqueados
  List<Map<String, dynamic>> get unlockedLevels {
    return _levels.where((level) => level['isUnlocked'] == true).toList();
  }

  // Função para obter personagens por levelId
  List<Map<String, dynamic>> getCharactersByLevel(int levelId) {
    try {
      final level = _levels.firstWhere((l) => l['id'] == levelId);
      final List<dynamic> characterIds = level['characterIds'];
      
      return _characters.where((char) => characterIds.contains(char['id'])).toList();
    } catch (e) {
      // Retorna uma lista vazia se o nível não for encontrado
      return [];
    }
  }

  // Função para obter personagem por ID
  Map<String, dynamic>? getCharacterById(int id) {
    try {
      return _characters.firstWhere((character) => character['id'] == id);
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  Widget buildCharacterListItem(Map<String, dynamic> character) {
    bool isSelected = _selectedCharacterId == character['id'];
    
    // Pegando o caminho da imagem 
    final String imagePath = character['image'] as String;

    return GestureDetector(
      onTap: () {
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
            color: isSelected ? Colors.yellow : const Color.fromARGB(255, 137, 83, 41),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: const [
            BoxShadow(
                color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))
          ],
        ),
        child: Row(
          children: [
            // Imagem do personagem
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
                  imagePath, // Usando o caminho do JSON
                  width: 50,
                  height: 50,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint('Erro ao carregar imagem do personagem na lista: $imagePath');
                    return const Icon(
                      Icons.warning_amber,
                      color: Color.fromARGB(255, 0, 0, 0),
                      size: 30,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Nome do personagem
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
        // Cabeçalho com número da fase e setas
        Padding(
          padding: const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0, bottom: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Seta Esquerda 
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
                  child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 25),
                  ),
                ),

              
              // Título centralizado 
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
              
              // Seta Direita 
              Opacity(
                opacity: _currentPage < unlockedLevels.length - 1 ? 1.0 : 0.0,
                child: GestureDetector(
                  onTap: () {
                    if (_currentPage < unlockedLevels.length - 1) {
                      _pageController?.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 25),
                  ),
                ),
            ],
          ),
        ),
        
        // Lista de personagens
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
      return Container(
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: cardBorderColor,
            width: 7,
          ),
          boxShadow: const [
          BoxShadow(
              color: Colors.black45, blurRadius: 10, offset: Offset(5, 5))
        ],
        ),
        child: const Center(
          child: Text(
            'Selecione um personagem',
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 24,
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    final character = getCharacterById(_selectedCharacterId!);
    if (character == null) {
      return Container(
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: cardBorderColor,
            width: 7,
          ),
          boxShadow: const [
          BoxShadow(
              color: Colors.black45, blurRadius: 10, offset: Offset(5, 5))
        ],
        ),
        child: const Center(
          child: Text(
            'Personagem não encontrado',
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 24,
              color: Colors.white,
            ),
          ),
        ),
      );
    }
    
    // Pegando o caminho da imagem
    final String imagePath = character['image'] as String;

    return Container(
      decoration: BoxDecoration(
        color: cardBgColor, 
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: cardBorderColor,
          width: 7, 
        ),
        boxShadow: const [
          BoxShadow(
              color: Colors.black45, blurRadius: 10, offset: Offset(5, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // TOPO: Imagem e Nome lado a lado
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Imagem do personagem
                Container(
                  width: 80, 
                  height: 80, 
                  decoration: BoxDecoration(
                    color: descriptionBgColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cardBorderColor, width: 3), 
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black45, blurRadius: 4, offset: Offset(2, 2))
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(
                      imagePath,
                      width: 80,
                      height: 80,
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint('Erro ao carregar imagem do personagem no detalhe: $imagePath');
                        return const Icon(
                          Icons.warning_amber,
                          color: Color.fromARGB(255, 0, 0, 0),
                          size: 35,
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(width: 14),
                
                // 2. Nome e Tipo
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          character['name'],
                          style: const TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 28,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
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
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // CORPO: Detalhes e Scroll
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
                    // 3. Descrição
                    RichText(
                      textAlign: TextAlign.justify,
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: 'VT323',
                          fontSize: 16,
                          color: descriptionTextColor,
                          height: 1.3,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Descrição: ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          TextSpan(
                            text: character['description'],
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 14),
                    
                    // 4. Main Defense ou Target
                    if (character['main_defense'] != null)
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 16,
                            color: descriptionTextColor,
                            height: 1.3,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Defesa Principal: ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            TextSpan(
                              text: character['main_defense'],
                            ),
                          ],
                        ),
                      ),
                    
                    if (character['target'] != null)
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 16,
                            color: descriptionTextColor,
                            height: 1.3,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Alvo: ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            TextSpan(
                              text: character['target'],
                            ),
                          ],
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color.fromARGB(255, 146, 204, 220),
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    if (unlockedLevels.isEmpty) {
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

    // Recupera o argumento passado na rota
    final initialLevelIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 0;
    
    // Inicializa apenas na primeira vez que o build é chamado
    if (!_isInitialized) {
      _currentPage = initialLevelIndex.clamp(0, unlockedLevels.length - 1);
      _pageController = PageController(initialPage: _currentPage);
      
      // Seleciona automaticamente o primeiro personagem da fase inicial
      final initialCharacters = getCharactersByLevel(unlockedLevels[_currentPage]['id']);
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
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                          final newLevelCharacters = getCharactersByLevel(unlockedLevels[index]['id']);
                          if (newLevelCharacters.isNotEmpty) {
                            _selectedCharacterId = newLevelCharacters.first['id'];
                          } else {
                            _selectedCharacterId = null;
                          }
                        });
                      },
                      itemCount: unlockedLevels.length,
                      itemBuilder: (context, index) {
                        return buildLevelPage(unlockedLevels[index]['id']);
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
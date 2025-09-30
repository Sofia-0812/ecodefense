import 'package:flutter/material.dart';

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

  // Simulação do JSON de personagens (cada personagem tem seu levelId)
  final List<Map<String, dynamic>> _charactersData = [
    {
      "id": 1,
      "nome": "Personagem 1",
      "foto": "assets/images/char1.png",
      "descricao": "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris. Esta é uma descrição longa para preencher mais espaço e garantir que o scroll funcione corretamente no novo design do card. O design rústico é um desafio, mas estamos conseguindo dar o visual de item de jogo retrô.",
      "ataque": "Golpe Devastador",
      "defesa": "Escudo de Ferro",
      "levelId": 1
    },
    {
      "id": 2,
      "nome": "Personagem 2",
      "foto": "assets/images/char2.png",
      "descricao": "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
      "ataque": "Rajada de Fogo",
      "defesa": "Barreira Mágica",
      "levelId": 1
    },
    {
      "id": 3,
      "nome": "Personagem 3",
      "foto": "assets/images/char3.png",
      "descricao": "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
      "ataque": "Ataque Sombrio",
      "defesa": "Reflexos Ágeis",
      "levelId": 1
    },
    {
      "id": 4,
      "nome": "Personagem 4",
      "foto": "assets/images/char4.png",
      "descricao": "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
      "ataque": "Tornado Cortante",
      "defesa": "Armadura de Vento",
      "levelId": 1
    },
    {
      "id": 5,
      "nome": "Personagem 5",
      "foto": "assets/images/char5.png",
      "descricao": "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
      "ataque": "Chuva de Meteoros",
      "defesa": "Campo de Força",
      "levelId": 2
    },
    {
      "id": 6,
      "nome": "Personagem 6",
      "foto": "assets/images/char6.png",
      "descricao": "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
      "ataque": "Lâmina Congelante",
      "defesa": "Muralha de Gelo",
      "levelId": 2
    },
    {
      "id": 7,
      "nome": "Personagem 7",
      "foto": "assets/images/char7.png",
      "descricao": "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
      "ataque": "Punho Trovejante",
      "defesa": "Pele de Diamante",
      "levelId": 3
    },
    {
      "id": 8,
      "nome": "Personagem 8",
      "foto": "assets/images/char8.png",
      "descricao": "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
      "ataque": "Flecha Perfurante",
      "defesa": "Capa da Invisibilidade",
      "levelId": 3
    },
    {
      "id": 9,
      "nome": "Personagem 9",
      "foto": "assets/images/char9.png",
      "descricao": "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
      "ataque": "Raio Destruidor",
      "defesa": "Armadura Celestial",
      "levelId": 4
    },
    {
      "id": 10,
      "nome": "Personagem 10",
      "foto": "assets/images/char10.png",
      "descricao": "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
      "ataque": "Tempestade Sombria",
      "defesa": "Escudo Etéreo",
      "levelId": 5
    }
  ];

  // Função para filtrar personagens por levelId
  List<Map<String, dynamic>> getCharactersByLevel(int levelId) {
    return _charactersData.where((character) => character['levelId'] == levelId).toList();
  }

  // Lista dos levels disponíveis (baseada nos levelIds existentes)
  List<int> get availableLevels {
    return _charactersData
        .map((character) => character['levelId'] as int)
        .toSet()
        .toList()
        ..sort();
  }

  // Função para obter personagem por ID
  Map<String, dynamic>? getCharacterById(int id) {
    try {
      return _charactersData.firstWhere((character) => character['id'] == id);
    } catch (e) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    // A inicialização será feita no build quando tivermos acesso ao context
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  Widget buildCharacterListItem(Map<String, dynamic> character) {
    bool isSelected = _selectedCharacterId == character['id'];
    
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
              child: const Icon(
                Icons.image,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            // Nome do personagem
            Expanded(
              child: Text(
                character['nome'],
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
              // Seta Esquerda - Apenas se não for a primeira fase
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
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 184, 129, 88),
                      borderRadius: BorderRadius.circular(50), 
                      border: Border.all(
                        color: const Color.fromARGB(255, 137, 83, 41),
                        width: 2,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white, size: 20),
                  ),
                ),
              ),
              
              // Título centralizado (Número do Level)
              Text(
                'Level ${availableLevels[_currentPage]}', 
                style: const TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 28,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              // Seta Direita - Apenas se não for a última fase
              Opacity(
                opacity: _currentPage < availableLevels.length - 1 ? 1.0 : 0.0,
                child: GestureDetector(
                  onTap: () {
                    if (_currentPage < availableLevels.length - 1) {
                      _pageController?.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 184, 129, 88),
                      borderRadius: BorderRadius.circular(50), 
                      border: Border.all(
                        color: const Color.fromARGB(255, 137, 83, 41),
                        width: 2,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: const Icon(Icons.arrow_forward_ios,
                        color: Colors.white, size: 20),
                  ),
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
    const Color cardBgColor = Color.fromARGB(255, 137, 83, 41); // Marrom escuro para o topo/fundo principal
    const Color cardBorderColor = Color.fromARGB(255, 70, 42, 21); // Borda bem escura
    const Color descriptionBgColor = Color.fromARGB(255, 220, 200, 170); // Cor clara (Padrão/Pergaminho)
    const Color descriptionTextColor = Color.fromARGB(255, 50, 30, 15); // Cor do texto escuro

    if (_selectedCharacterId == null) {
      return Container(
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: cardBorderColor,
            width: 8,
          ),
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
            width: 8,
          ),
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

    return Container(
      decoration: BoxDecoration(
        color: cardBgColor, 
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: cardBorderColor,
          width: 8, 
        ),
        boxShadow: const [
          BoxShadow(
              color: Colors.black45, blurRadius: 10, offset: Offset(5, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // TOPO: Imagem e Nome (Mantendo o Marrom Escuro)
          Padding(
            padding: const EdgeInsets.only(top: 16.0, bottom: 8.0, left: 16.0, right: 16.0),
            child: Column(
              children: [
                // 1. Imagem do personagem
                Container(
                  width: 80, 
                  height: 80, 
                  decoration: BoxDecoration(
                    color: descriptionBgColor,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: cardBorderColor, width: 3), 
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black45, blurRadius: 4, offset: Offset(2, 2))
                    ],
                  ),
                  child: const Icon(
                    Icons.image,
                    color: Colors.white,
                    size: 50,
                  ),
                ),

                const SizedBox(height: 10),
                
                // 2. Título (Nome do Personagem)
                Text(
                  character['nome'],
                  style: const TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 32,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const Divider(height: 24, thickness: 2, color: Color.fromARGB(255, 220, 200, 170)),
              ],
            ),
          ),

          // CORPO: Detalhes e Scroll
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              decoration: BoxDecoration(
                color: descriptionBgColor, // Fundo CLARO para o bloco de texto
                borderRadius: BorderRadius.circular(10), 
                border: Border.all(color: cardBorderColor, width: 2),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 3. Descrição
                    const Text(
                      'Descrição:',
                      style: TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 24,
                        color: descriptionTextColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      character['descricao'],
                      style: const TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 18,
                        color: descriptionTextColor,
                        height: 1.3,
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // 4. Ataque
                    const Text(
                      'Ataque:',
                      style: TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 24,
                        color: descriptionTextColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      character['ataque'],
                      style: const TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 18,
                        color: descriptionTextColor,
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // 5. Defesa
                    const Text(
                      'Defesa:',
                      style: TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 24,
                        color: descriptionTextColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      character['defesa'],
                      style: const TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 18,
                        color: descriptionTextColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Recupera o argumento passado na rota
    final initialLevelIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 0;
    
    // Inicializa apenas na primeira vez que o build é chamado
    if (!_isInitialized) {
      _currentPage = initialLevelIndex;
      _pageController = PageController(initialPage: initialLevelIndex);
      
      // Seleciona automaticamente o primeiro personagem da fase inicial
      final initialCharacters = getCharactersByLevel(availableLevels[initialLevelIndex]);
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
                  flex: 1,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(8, 50, 8, 8), 
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                          final newLevelCharacters = getCharactersByLevel(availableLevels[index]);
                          if (newLevelCharacters.isNotEmpty) {
                            _selectedCharacterId = newLevelCharacters.first['id'];
                          } else {
                            _selectedCharacterId = null;
                          }
                        });
                      },
                      itemCount: availableLevels.length,
                      itemBuilder: (context, index) {
                        return buildLevelPage(availableLevels[index]);
                      },
                    ),
                  ),
                ),
                
                Expanded(
                  flex: 1,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    height: MediaQuery.of(context).size.height * 0.9,
                    width: MediaQuery.of(context).size.height * 0.9 * 0.8,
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
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color.fromARGB(255, 137, 83, 41),
                    width: 2,
                  ),
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
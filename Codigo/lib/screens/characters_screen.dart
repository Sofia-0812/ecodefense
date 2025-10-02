import 'package:flutter/material.dart';

class Personagem {
  final String nome;
  final String foto;
  final String descricao;
  final String ataque;
  final String defesa;

  Personagem({
    required this.nome,
    required this.foto,
    required this.descricao,
    required this.ataque,
    required this.defesa,
  });
}

class CharactersScreen extends StatelessWidget {
    CharactersScreen({Key? key}) : super(key: key);

  // Lista de personagens por nível
    final List<List<Personagem>> personagensPorNivel = [
    [
      Personagem(
        nome: 'Personagem 1',
        foto: '', // placeholder
        descricao: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
        ataque: 'Lorem ipsum',
        defesa: 'Lorem ipsum',
      ),
      Personagem(
        nome: 'Personagem 2',
        foto: '',
        descricao: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
        ataque: 'Lorem ipsum',
        defesa: 'Lorem ipsum',
      ),
      Personagem(
        nome: 'Personagem 3',
        foto: '',
        descricao: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
        ataque: 'Lorem ipsum',
        defesa: 'Lorem ipsum',
      ),
      Personagem(
        nome: 'Personagem 4',
        foto: '',
        descricao: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
        ataque: 'Lorem ipsum',
        defesa: 'Lorem ipsum',
      ),
    ],
    [
      Personagem(
        nome: 'Personagem 5',
        foto: '',
        descricao: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
        ataque: 'Lorem ipsum',
        defesa: 'Lorem ipsum',
      ),
      Personagem(
        nome: 'Personagem 6',
        foto: '',
        descricao: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
        ataque: 'Lorem ipsum',
        defesa: 'Lorem ipsum',
      ),
    ],
    [
      Personagem(
        nome: 'Personagem 7',
        foto: '',
        descricao: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
        ataque: 'Lorem ipsum',
        defesa: 'Lorem ipsum',
      ),
      Personagem(
        nome: 'Personagem 8',
        foto: '',
        descricao: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
        ataque: 'Lorem ipsum',
        defesa: 'Lorem ipsum',
      ),
    ],
  ];

  Widget buildCharacterCard(BuildContext context, Personagem personagem, Color color) {
    final double cardWidth = MediaQuery.of(context).size.width * 0.20;
    return GestureDetector(
      onTap: () {
        // Ação ao clicar no card
      },
      child: Container(
        width: cardWidth.clamp(90, 150),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color.fromARGB(255, 137, 83, 41), width: 3),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: cardWidth * 0.6,
                height: cardWidth * 0.6,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.image, size: 32, color: Colors.white), // placeholder
              ),
              const SizedBox(height: 8),
              Text(
                personagem.nome,
                style: const TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(personagem.nome, 
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontFamily: 'VT323', fontSize: 30)),
                      
                      content: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.image, size: 40, color: Colors.white),
                          ),
                          const SizedBox(width: 16),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      const TextSpan(
                                        text: 'Descrição: ',
                                        style: TextStyle(fontFamily: 'VT323', fontSize: 18, fontWeight: FontWeight.bold),
                                      ),
                                      TextSpan(
                                        text: personagem.descricao,
                                        style: const TextStyle(fontFamily: 'VT323', fontSize: 18),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      const TextSpan(
                                        text: 'Ataque: ',
                                        style: TextStyle(fontFamily: 'VT323', fontSize: 18, fontWeight: FontWeight.bold),
                                      ),
                                      TextSpan(
                                        text: personagem.ataque,
                                        style: const TextStyle(fontFamily: 'VT323', fontSize: 18),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      const TextSpan(
                                        text: 'Defesa: ',
                                        style: TextStyle(fontFamily: 'VT323', fontSize: 18, fontWeight: FontWeight.bold),
                                      ),
                                      TextSpan(
                                        text: personagem.defesa,
                                        style: const TextStyle(fontFamily: 'VT323', fontSize: 18),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Fechar'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text(
                  'Saiba mais',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'VT323',
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLevelRow(BuildContext context, String level, List<Personagem> personagens) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          level,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'VT323',
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: personagens
                .map((personagem) => buildCharacterCard(
                      context,
                      personagem,
                      const Color.fromARGB(255, 184, 129, 88),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PERSONAGENS', style: TextStyle(fontFamily: 'VT323', fontSize: 38)),
        centerTitle: true,
        backgroundColor: Colors.green[700],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/fases');
          },
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF97D3E6),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              buildLevelRow(context, 'LEVEL 1', personagensPorNivel[0]),
              buildLevelRow(context, 'LEVEL 2', personagensPorNivel[1]),
              buildLevelRow(context, 'LEVEL 3', personagensPorNivel[2]),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  _LevelScreenState createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size; // dimensões da tela
    final cardWidth = size.width * 0.2;
    final cardHeight = size.height * 0.5;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      body: Stack(
        children: [
          // Conteúdo principal (cards) centralizado na tela inteira
          Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(10, (index) {
                  // porcentagens simples do cardHeight
                  final titleH = cardHeight * 0.15;
                  final imageH = cardHeight * 0.30;
                  final spacerH = cardHeight * 0.04;
                  final buttonH = cardHeight * 0.15;

                  return Container(
                    width: cardWidth,
                    height: cardHeight,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 184, 129, 88),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color.fromARGB(255, 137, 83, 41),
                        width: 3,
                      ),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(2, 2))
                      ],
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: spacerH),
                        // título
                        SizedBox(
                          height: titleH,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Fase ${index + 1}',
                                style: const TextStyle(
                                  fontFamily: 'VT323',
                                  color: Colors.white,
                                  fontSize: 26,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: spacerH),
                        SizedBox(
                          height: imageH,
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.image,
                                    color: Colors.white, size: 32),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: spacerH),
                        SizedBox(
                          height: buttonH,
                          width: cardWidth * 0.8,
                          child: ElevatedButton(
                            onPressed: () => debugPrint('Novos personagens Fase ${index + 1}'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(255, 75, 113, 57),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: const Text('Personagens',
                                  style: TextStyle(
                                      fontFamily: 'VT323',
                                      color: Colors.white,
                                      fontSize: 13)),
                            ),
                          ),
                        ),
                        SizedBox(height: spacerH),
                        SizedBox(
                          height: buttonH,
                          width: cardWidth * 0.8,
                          child: ElevatedButton(
                            onPressed: () =>
                                debugPrint('Jogar Fase ${index + 1}'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color.fromARGB(255, 129, 193, 97),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: const Text('Jogar',
                                  style: TextStyle(
                                      fontFamily: 'VT323',
                                      color: Colors.white,
                                      fontSize: 13)),
                            ),
                          ),
                        ),
                        SizedBox(height: spacerH),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
          // Botão de voltar posicionado no canto superior esquerdo
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: IconButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 184, 129, 88),
                   shape: const CircleBorder(
                    side: BorderSide(
                      color: Color.fromARGB(255, 137, 83, 41), 
                      width: 2, 
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:scroll_snap_list/scroll_snap_list.dart';

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  _LevelScreenState createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {

  // Simulação do JSON (por enquanto ainda usarei os placeholders para as imagens)
  final List<Map<String, dynamic>> _levelsData = [
    {
      "id": 1,
      "isUnlocked": true,
      "image": "assets/images/level1.png", 
    },
    {
      "id": 2,
      "isUnlocked": true,
      "image": "assets/images/level2.png", 
    },
    {
      "id": 3,
      "isUnlocked": false,
      "image": "assets/images/level3.png", 
    },
    {
      "id": 4,
      "isUnlocked": false,
      "image": "assets/images/level4.png", 
    },
    {
      "id": 5,
      "isUnlocked": false,
      "image": "assets/images/level5.png", 
    },
    {
      "id": 6,
      "isUnlocked": false,
      "image": "assets/images/level6.png", 
    },
    {
      "id": 7,
      "isUnlocked": false,
      "image": "assets/images/level7.png", 
    },
    {
      "id": 8,
      "isUnlocked": false,
      "image": "assets/images/level8.png", 
    },
    {
      "id": 9,
      "isUnlocked": false,
      "image": "assets/images/level9.png", 
    },
    {
      "id": 10,
      "isUnlocked": false,
      "image": "assets/images/level10.png", 
    },
  ];

  // ValueNotifier para atualizar apenas o que precisa (o botão)
  final ValueNotifier<int> _focusedIndex = ValueNotifier<int>(0);

  @override
  void dispose() {
    _focusedIndex.dispose();
    super.dispose();
  }

  Widget _buildItemList(BuildContext context, int index) {

    final levelData = _levelsData[index];
    final bool isUnlocked = levelData['isUnlocked'];

    return RepaintBoundary(
      child: SizedBox(
        width: 180,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none, // Permite que o botão saia dos limites do Stack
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
                    style: const TextStyle(
                      fontFamily: 'VT323',
                      color: Colors.white,
                      fontSize: 26,
                    ),
                  ),
                  Container( // Placeholder da imagem
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white24, 
                      borderRadius: BorderRadius.circular(12), 
                    ),
                    child: const Icon(
                      Icons.image,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    height: 40,
                    child: ElevatedButton(
                      onPressed: isUnlocked 
                              ? () => debugPrint('Personagens Fase ${levelData['id']}')
                              : null, // null desabilita o botão
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isUnlocked
                              ? const Color.fromARGB(255, 75, 113, 57)
                              : const Color.fromARGB(255, 146, 144, 144), // Cinza quando bloqueado
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Personagens',
                            style: TextStyle(
                                fontFamily: 'VT323',
                                color: isUnlocked ? Colors.white : Colors.white54,
                                fontSize: 15)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8, width: 40),
                ],
              ),
            ),

            // Botão jogar (liberado) ou cadeado (bloqueado) sobreposto na parte inferior do card
            Positioned(
              bottom: -25, 
              child: ValueListenableBuilder<int>(
                valueListenable: _focusedIndex,
                builder: (context, focusedIndex, child) {
                  final bool isFocused = focusedIndex == index;
                  return AnimatedOpacity(
                    duration: const Duration(milliseconds: 120), // Animação para aparecer o botão
                    opacity: isFocused ? 1.0 : 0.0, // Aparece quando o card está no foco
                    child: SizedBox(
                      height: 35,
                      width: 82,
                      child: isUnlocked 
                              ? ElevatedButton( // Se a fase estiver desbloqueada é um botão verde para jogar
                                  onPressed: () => debugPrint('Jogar Fase ${levelData['id']}'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromARGB(255, 129, 193, 97),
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
                              : Container( // Se a fase estiver bloqueada é um ícone de cadeado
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
              ],
            ),
            const SizedBox(height: 30), // Espaço extra para o botão sobreposto
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      body: Stack(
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
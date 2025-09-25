import 'package:flutter/material.dart';
import 'package:scroll_snap_list/scroll_snap_list.dart';

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  _LevelScreenState createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  final List<int> _levels = List.generate(10, (index) => index + 1);

  // ValueNotifier para atualizar apenas o que precisa (o botão)
  final ValueNotifier<int> _focusedIndex = ValueNotifier<int>(0);

  @override
  void dispose() {
    _focusedIndex.dispose();
    super.dispose();
  }

  Widget _buildItemList(BuildContext context, int index) {
    return RepaintBoundary(
      child: SizedBox(
        width: 150,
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
                    'Fase ${_levels[index]}',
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
                      onPressed: () =>
                          debugPrint('Novos personagens Fase ${_levels[index]}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color.fromARGB(255, 75, 113, 57),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Personagens',
                            style: TextStyle(
                                fontFamily: 'VT323',
                                color: Colors.white,
                                fontSize: 15)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8, width: 40),
                ],
              ),
            ),

            // Botão jogar sobreposto na parte inferior do card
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
                      child: ElevatedButton(
                        onPressed:
                            isFocused ? () => debugPrint('Jogar Fase ${_levels[index]}') : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 129, 193, 97),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          // Sombra para destacar o botão sobreposto
                          elevation: 4,
                        ),
                        child: Text(
                          'Jogar',
                          style: const TextStyle(
                            fontFamily: 'VT323',
                            fontSize: 16,
                            color: Colors.white,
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

        const SizedBox(height: 20), // Espaço extra para o botão sobreposto
      ],
      ),
    )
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
                  itemSize: 150,
                  dynamicItemSize: true,
                  onItemFocus: (index) {
                    _focusedIndex.value = index;
                  },
                  itemCount: _levels.length,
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
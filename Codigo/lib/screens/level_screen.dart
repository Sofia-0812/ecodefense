import 'package:flutter/material.dart';
import 'package:scroll_snap_list/scroll_snap_list.dart';

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  _LevelScreenState createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  // Apenas a lista de dados para gerar os cards
  final List<int> _levels = List.generate(10, (index) => index + 1);

  Widget _buildItemList(BuildContext context, int index){
    return SizedBox(
      width: 150,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 184, 129, 88),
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
                SizedBox(height: 3, width: 40),
                Text(
                      'Fase ${_levels[index]}',
                      style: const TextStyle(
                        fontFamily: 'VT323',
                        color: Colors.white,
                        fontSize: 26,
                      ),
                ),
                Container( // Placeholder para a imagem
                  width: 70,
                  height: 70,
                  color: Colors.grey, 
                  child: Icon(Icons.image, color: Colors.white, size: 70),
                ),
                SizedBox(
                  width: 120, 
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () => debugPrint('Novos personagens Fase ${_levels[index]}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 75, 113, 57),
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
                              fontSize: 15)
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8, width: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 146, 204, 220),
      body: Stack(
        children: [
          // Conteúdo principal
          Column(
            children: [
              Expanded(
                child: ScrollSnapList(
                  itemBuilder: _buildItemList,
                  itemSize: 150,
                  dynamicItemSize: true,
                  onItemFocus: (index) {},
                  itemCount: _levels.length,
                ),
              ),
            ],
          ),

          // Botão de voltar no canto superior esquerdo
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

/*class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  _LevelScreenState createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {

  List<int> data = [
    10,9,8,7,6,5,4,3,2,1
  ];

  Widget _buildItemList(BuildContext context, int index){
    return Container(
      width: 150,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            color: Colors.yellow,
            width: 150,
            height: 200,
            child: Center(
              child: Text('${data[index]}',style: TextStyle(fontSize: 50.0,color: Colors.black),),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Horizontal list',style: TextStyle(color: Colors.white),),
        centerTitle: true,
      ),
      body: Container(
        child: Column(
          children: [
            Expanded(
                child: ScrollSnapList(
                    itemBuilder: _buildItemList,
                    itemSize: 150,
                  dynamicItemSize: true,
                  onItemFocus: (index) {},
                  itemCount: data.length,
                )
            ),
          ],
        ),
      ),
    );
  }
}*/
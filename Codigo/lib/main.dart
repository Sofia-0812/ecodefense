import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'routes/routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:ecodefense/progression_graph.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "***REMOVED***",
        authDomain: "my-project-ti4.firebaseapp.com",
        projectId: "my-project-ti4",
        storageBucket: "my-project-ti4.firebasestorage.app",
        messagingSenderId: "941902318060",
        appId: "1:941902318060:web:aab41e31fc316a9a0198c9"
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  print('Firebase inicializado!');

  // Criar grafo de dependências
  final graph = _createProgressionGraph();

  runApp(Main(graph: graph));
}

ProgressionGraph _createProgressionGraph() {
  final structure = [
    {
      "id": 1,
      "newCharacters": [1, 2, 3],
    },
    {
      "id": 2,
      "newCharacters": [4, 5, 6],
    },
    {
      "id": 3,
      "newCharacters": [7, 8],
    },
    {"id": 4, "newCharacters": []},
    {"id": 5, "newCharacters": []},
  ];

  final graph = ProgressionGraph();

  // Criar nós
  for (var levelData in structure) {
    final levelId = levelData['id'] as int;
    final levelNode = Node(type: NodeType.level, id: levelId);
    graph.addNode(levelNode);
    final newCharacters = (levelData['newCharacters'] as List).cast<int>();
    for (var charId in newCharacters) {
      final charNode = Node(type: NodeType.character, id: charId);
      graph.addNode(charNode);
    }
  }

  // Criar arestas
  for (var levelData in structure) {
    final levelId = levelData['id'] as int;
    final levelNode = graph.findLevel(levelId)!;
    final newCharacters = (levelData['newCharacters'] as List).cast<int>();
    for (var charId in newCharacters) {
      final charNode = graph.findCharacter(charId)!;
      graph.addEdge(levelNode, charNode);
    }
    if (levelId > 1) {
      final prevLevelNode = graph.findLevel(levelId - 1);
      if (prevLevelNode != null) {
        graph.addEdge(prevLevelNode, levelNode);
      }
    }
  }

  return graph;
}

class Main extends StatelessWidget {
  final ProgressionGraph graph;

  const Main({super.key, required this.graph});

  @override
  Widget build(BuildContext context) {
    return Provider<ProgressionGraph>.value(
      value: graph,
      child: MaterialApp(
        title: 'Ecodefense',
        debugShowCheckedModeBanner: false,
        initialRoute: Routes.home,
        routes: Routes.routes,
      ),
    );
  }
}

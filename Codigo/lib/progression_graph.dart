// Tipos de nós
enum NodeType { level, character }

// Classe Nó
class Node {
  final int id;
  final NodeType type;

  Node({
    required this.id,
    required this.type,
  });
}

// Classe Aresta
class Edge {
  final Node from;
  final Node to;

  Edge({required this.from, required this.to});
}

// Classe do Grafo de Progressão
class ProgressionGraph {
  final List<Node> nodes = [];
  final List<Edge> edges = [];

  ProgressionGraph();

  // Adiciona um nó ao grafo
  void addNode(Node node) {
    if (!nodes.contains(node)) {
      nodes.add(node);
    }
  }

  // Adiciona uma aresta: from -> to (to depende de from)
  // from desbloqueia to
  void addEdge(Node from, Node to) {
    final edge = Edge(from: from, to: to);
    if (!edges.contains(edge)) {
      edges.add(edge);
    }
  }

  // Busca nível por ID 
  Node? findLevel(int levelId) {
    for (var node in nodes) {
      if (node.type == NodeType.level && node.id == levelId) {
        return node;
      }
    }
    return null;
  }

  // Busca personagem por ID 
  Node? findCharacter(int characterId) {
    for (var node in nodes) {
      if (node.type == NodeType.character && node.id == characterId) {
        return node;
      }
    }
    return null;
  }

  // Retorna todos os predecessores diretos de um nó (nós que desbloqueiam este)
  List<Node> getPredecessors(Node node) {
    final predecessors = <Node>[];
    for (var edge in edges) {
      if (edge.to == node) {
        predecessors.add(edge.from);
      }
    }
    return predecessors;
  }

  // Retorna todos os sucessores diretos de um nó (nós que este desbloqueia)
  List<Node> getSuccessors(Node node) {
    final successors = <Node>[];
    for (var edge in edges) {
      if (edge.from == node) {
        successors.add(edge.to);
      }
    }
    return successors;
  }

  // Retorna todos os nós alcançáveis seguindo para trás (BFS reverso)
  // Segue as arestas na direção to <- from (as dependências deste nó)
  Set<Node> reverseBFS(Node startNode) {
    final reachable = <Node>{};
    final queue = <Node>[startNode];
    final visited = <Node>{startNode};

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      reachable.add(current);

      final predecessors = getPredecessors(current);
      for (var pred in predecessors) {
        if (!visited.contains(pred)) {
          visited.add(pred);
          queue.add(pred);
        }
      }
    }

    return reachable;
  }

  // Retorna todos os níveis desbloqueados até o nível especificado
  Set<int> getUnlockedLevels(int completedLevelId) {
    final completedLevel = findLevel(completedLevelId);
    if (completedLevel == null) return {};

    // Busca para trás: tudo que foi necessário para chegar até aqui
    final reachable = reverseBFS(completedLevel);
    final unlockedLevels = <int>{};

    for (var node in reachable) {
      if (node.type == NodeType.level) {
        unlockedLevels.add(node.id);
      }
    }

    return unlockedLevels;
  }

  // Retorna todos os personagens desbloqueados até o nível especificado
  Set<int> getUnlockedCharacters(int completedLevelId) {
    final completedLevel = findLevel(completedLevelId);
    if (completedLevel == null) return {};

    // Busca para trás: todos os níveis alcançados até aqui
    final reachable = reverseBFS(completedLevel);
    final unlockedChars = <int>{};

    // Para cada nível alcançado, busca seus personagens sucessores
    for (var node in reachable) {
      if (node.type == NodeType.level) {
        final successors = getSuccessors(node);
        for (var succ in successors) {
          if (succ.type == NodeType.character) {
            unlockedChars.add(succ.id);
          }
        }
      }
    }

    return unlockedChars;
  }

  // Retorna todos os personagens desbloqueados diretamente por um nível
  Set<int> getCharactersUnlockedByLevel(int levelId) {
    final levelNode = findLevel(levelId);
    if (levelNode == null) return {};

    final directCharacters = <int>{};
    final successors = getSuccessors(levelNode);

    for (var succ in successors) {
      if (succ.type == NodeType.character) {
        directCharacters.add(succ.id);
      }
    }
    return directCharacters;
  }
}

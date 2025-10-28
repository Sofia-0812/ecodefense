import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:ecodefense/game/ecodefense.dart';

class QuizMenuOverlay extends StatefulWidget {
  final MyGame game;
  final int levelIndex;

  const QuizMenuOverlay({super.key, required this.game, required this.levelIndex});

  @override
  State<QuizMenuOverlay> createState() => _QuizMenuOverlayState();
}

class _QuizMenuOverlayState extends State<QuizMenuOverlay> {
  late Future<Questao> _questaoFuture;
  String? _feedback; // 'Correto!' ou 'Errou!'
  String? _alternativaSelecionada;

  @override
  void initState() {
    super.initState();
    // Pausa o jogo quando o overlay de quiz é aberto
    try {
      widget.game.pauseEngine();
    } catch (e) {
      debugPrint('Não foi possível pausar o jogo: $e');
    }

    _questaoFuture = _fetchQuestao();
  }
  

  // --- CLASSE E CONFIGURAÇÃO DA API (modelo semelhante ao `main.dart`) ---
  // Atenção: a chave de API está aqui porque você tinha ela em `main.dart`.
  // Para segurança, prefira mover para variáveis de ambiente ou arquivo seguro.
  static const String _apiKey = '***REMOVED***';

  // Cliente do Gemini
  static final GenerativeModel _model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: _apiKey,
  );

  // NOTE: construímos o prompt dinamicamente em _fetchQuestao(), usando
  // widget.game.escolheAlgumaDefesaAleatoriamente() para obter uma defesa da fase atual.

  Future<Questao> _fetchQuestao() async {
    try {
      // Gera o prompt dinamicamente incluindo o nome de uma defesa da fase atual
      final tema = _escolheAlgumaDefesaAleatoriamente();
      final String promptTexto = '''
Crie uma pergunta de múltipla escolha sobre "Sustentabilidade Ambiental" com 4 alternativas, onde apenas uma é a correta.
A pergunta deve ser clara e objetiva, adequada para um público de 6 a 10 anos.
A pergunta deve conter um tema relacionado a "$tema".
A resposta deve ser formatada estritamente como um objeto JSON.
O JSON deve ter a seguinte estrutura:
{
  "pergunta": "...",
  "alternativas": [
    {"letra": "A", "texto": "..."},
    {"letra": "B", "texto": "..."},
    {"letra": "C", "texto": "..."},
    {"letra": "D", "texto": "..."}
  ],
  "resposta_correta": "A"
}
''';

      final response = await _model.generateContent([
        Content.text(promptTexto),
      ]);

      String jsonString = response.text!.trim();

      // Remove blocos ```json caso o modelo inclua
      if (jsonString.startsWith('```json')) {
        final end = jsonString.lastIndexOf('```');
        if (end > 0) {
          jsonString = jsonString.substring('```json'.length, end);
        }
      }

      final Map<String, dynamic> jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      return Questao.fromJson(jsonMap);
    } catch (e) {
      debugPrint('Erro gerando questão via Gemini: $e');
      throw Exception('Falha ao gerar questão com a API Gemini: $e');
    }
  }

  void _verificarResposta(String letra, String correta) {
    if (_alternativaSelecionada != null) return; // evita múltiplas seleções

    setState(() {
      _alternativaSelecionada = letra;
      if (letra == correta) {
        _feedback = 'Correto! 🎉';
        widget.game.increaseMoney(50);
      } else {
        _feedback = 'Errou! A resposta correta é $correta.';
      }
    });
  }

  /// Escolhe o nome de uma defesa desbloqueada NA fase atual, usando os dados
  /// já carregados em `widget.game.currentLevelDefenses`. Se não houver nenhuma
  /// defesa na fase atual, faz fallback para `widget.game.availableDefenses` ou
  /// retorna 'sustentabilidade' como último recurso.
  String _escolheAlgumaDefesaAleatoriamente() {
    try {
      final current = widget.game.currentLevelDefenses;
      if (current.isNotEmpty) {
        final rnd = Random();
        final pick = current[rnd.nextInt(current.length)];
        return (pick['name'] ?? pick['nome'] ?? 'sustentabilidade').toString();
      }

      final all = widget.game.availableDefenses;
      if (all.isNotEmpty) {
        final rnd = Random();
        final pick = all[rnd.nextInt(all.length)];
        return (pick['name'] ?? pick['nome'] ?? 'sustentabilidade').toString();
      }

      return 'sustentabilidade';
    } catch (e) {
      debugPrint('Erro ao escolher defesa aleatória no overlay: $e');
      return 'sustentabilidade';
    }
  }

  @override
  Widget build(BuildContext context) {
  
    return Stack(
      children: [
        // Fundo escurecido
        Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(0.7),
          ),
        ),

        // Menu central
        Center(
          child: Container(
            width: 720,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 190, 135, 93),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: const Color.fromARGB(255, 137, 83, 41),
                width: 8,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 12,
                  offset: Offset(6, 6),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: FutureBuilder<Questao>(
              future: _questaoFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.white));
                } else if (snapshot.hasError) {
                  return Text(
                    'Erro: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                    textAlign: TextAlign.center,
                  );
                } else if (snapshot.hasData) {
                  final questao = snapshot.data!;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Quiz Sustentável',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Pergunta
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 137, 83, 41),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          questao.pergunta,
                          style: const TextStyle(color: Colors.white, fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 26),

                      // Alternativas
                      _buildAlternativasGrid(questao),

                      const SizedBox(height: 20),

                      // Feedback
                      if (_feedback != null)
                        Text(
                          _feedback!,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _feedback!.startsWith('Correto') ? Colors.greenAccent[100] : Colors.redAccent,
                          ),
                          textAlign: TextAlign.center,
                        ),

                      const SizedBox(height: 18),

                      // Botões de ação
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () {
                              // Resume engine e fecha o overlay, reexibindo o botão de quiz
                              try {
                                widget.game.resumeEngine();
                              } catch (e) {
                                debugPrint('Não foi possível resumir o jogo: $e');
                              }
                              widget.game.overlays.remove('quiz_menu');
                              widget.game.overlays.add('quiz_button');
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 26),
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 129, 193, 97),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color.fromARGB(255, 37, 108, 40), width: 3),
                              ),
                              child: const Text(
                                'Fechar',
                                style: TextStyle(color: Colors.white, fontSize: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }
                return const Center(child: Text('Nenhum dado.'));
              },
            ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAlternativasGrid(Questao questao) {
    final List<Widget> alternativaWidgets = questao.alternativas.map((alt) {
      final String letra = alt['letra'] ?? '';
      final String texto = alt['texto'] ?? '';
      final bool isSelected = _alternativaSelecionada == letra;

      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: _alternativaSelecionada == null
                ? () => _verificarResposta(letra, questao.respostaCorreta)
                : null,
            child: Container(
              height: 100,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 220, 160, 110),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: isSelected ? const Offset(1, 1) : const Offset(4, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$letra. $texto',
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      );
    }).toList();

    // Garante que existem 4 alternativas; se não, preenche com espaços
    while (alternativaWidgets.length < 4) {
      alternativaWidgets.add(Expanded(child: Container()));
    }

    return Column(
      children: [
        Row(children: [alternativaWidgets[0], alternativaWidgets[1]]),
        Row(children: [alternativaWidgets[2], alternativaWidgets[3]]),
      ],
    );
  }
}

// Modelo local de questão, similar ao usado em `main.dart`.
class Questao {
  final String pergunta;
  final List<Map<String, dynamic>> alternativas;
  final String respostaCorreta;

  Questao({
    required this.pergunta,
    required this.alternativas,
    required this.respostaCorreta,
  });

  Questao.fromJson(Map<String, dynamic> json)
      : pergunta = json['pergunta'] as String,
        alternativas = (json['alternativas'] as List)
            .map((item) => item as Map<String, dynamic>)
            .toList(),
        respostaCorreta = json['resposta_correta'] as String;
}
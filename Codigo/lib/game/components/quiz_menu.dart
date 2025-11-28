import 'dart:convert';
import 'dart:math';
import 'package:ecodefense/game/managers/music_manager.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:ecodefense/game/ecodefense.dart';
import 'package:ecodefense/game/components/quiz_metrics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../tts_service.dart';

// --- Prefetch manager (kept in this file so quiz logic stays in quiz layer) ---
Future<Map<String, dynamic>>? _prefetchFuture;
bool _quizUsed = false;

/// Start prefetching quiz data for the given game/level. Safe to call multiple times.
void startPrefetchForLevel(MyGame game) {
  _prefetchFuture ??= _generateQuestionJson(game);
}

/// Marks the quiz as used for the current level and clears any prefetched data.
void markQuizAsUsedLocal() {
  _quizUsed = true;
  _prefetchFuture = null;
}

void restartQuiz() {
  _quizUsed = false;
}

/// Public getter so other UI (e.g., the quiz button) can reflect the used state.
bool isQuizUsed() => _quizUsed;

/// Internal generator that calls Gemini and returns parsed JSON map.
Future<Map<String, dynamic>> _generateQuestionJson(MyGame game) async {
  // Uses same prompt generation logic previously in this file.
  // Keep the API client/config here.
  const String _apiKey = '***REMOVED***';
  final GenerativeModel _model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: _apiKey,
  );
  final current = game.availableDefenses;
  Map<String, dynamic> pick;
  Random rnd;
  try {
    // choose a theme based on defenses available in the current level
    String info_personagens = 'sustentabilidade';
    try {
      rnd = Random();
      pick = current[rnd.nextInt(current.length)];
      info_personagens =
          ('Nome: ${pick['name']}, descricao: ${pick['description'] ?? 'sustentabilidade'}')
              .toString();
      debugPrint('Info personagem: $info_personagens');
    } catch (_) {}

    final String promptTexto =
        '''
Crie uma pergunta de múltipla escolha sobre "Sustentabilidade Ambiental" com 4 alternativas, onde apenas uma é a correta.
A pergunta é um quiz para um jogo que pretende ensinar crianças sobre a importância de cuidar do meio ambiente a partir dos seus personagens.
Existem defesas, que representam as soluções para algumas causas ambientais, que são os inimigos. 
A pergunta deve ser possível de ser respondida apenas com as informacoes fornecidas a partir dos personagens: "$info_personagens".
Se o personagem for sobre o painel solar, não pergunte sobre solzinhos, ou algo relacionado a jogabilidade do jogo.
A pergunta deve ser clara e objetiva, adequada para um público de 6 a 9 anos.
A resposta deve ser formatada estritamente como um objeto JSON.
As alternativas devem possuir no máximo 75 caracteres cada.
A pergunta deve ter no máximo 100 caracteres.
O JSON deve ter a seguinte estrutura:
{
  "pergunta": "...",
  "alternativas": [
    {"letra": "A", "texto": "..."},
    {"letra": "B", "texto": "..."},
    {"letra": "C", "texto": "..."},
    {"letra": "D", "texto": "..."}
  ],
  "resposta_correta": "..."
}
''';

    final response = await _model.generateContent([Content.text(promptTexto)]);

    String jsonString = response.text!.trim();
    if (jsonString.startsWith('```json')) {
      final end = jsonString.lastIndexOf('```');
      if (end > 0) {
        jsonString = jsonString.substring('```json'.length, end);
      }
    }

    final Map<String, dynamic> jsonMap =
        json.decode(jsonString) as Map<String, dynamic>;
    return jsonMap;
  } catch (e) {
    debugPrint('Erro gerando questão via Gemini (prefetch): $e');
    rethrow;
  }
}

class QuizMenuOverlay extends StatefulWidget {
  final MyGame game;
  final int levelIndex;
  final MusicManager musica = MusicManager();

  QuizMenuOverlay({super.key, required this.game, required this.levelIndex});

  @override
  State<QuizMenuOverlay> createState() => _QuizMenuOverlayState();
}

class _QuizMenuOverlayState extends State<QuizMenuOverlay> {
  late Future<Questao> _questaoFuture;
  String? _feedback; // 'Correto!' ou 'Errou!'
  String? _alternativaSelecionada;

  late TtsService _tts;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _speakingId;

  @override
  void initState() {
    super.initState();

    _tts = TtsService(""); // a chave fica só no backend

    // Pausa o jogo quando o overlay de quiz é aberto
    try {
      widget.game.pauseEngine();
      widget.musica.pause();
    } catch (e) {
      debugPrint('Não foi possível pausar o jogo: $e');
    }

    _questaoFuture = _fetchQuestao();

    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _speakingId = null);
    });
  }

  // --- CLASSE E CONFIGURAÇÃO DA API (modelo semelhante ao `main.dart`) ---
  // Atenção: a chave de API está aqui porque você tinha ela em `main.dart`.
  // Para segurança, prefira mover para variáveis de ambiente ou arquivo seguro.
  Future<Questao> _fetchQuestao() async {
    try {
      final Map<String, dynamic> jsonMap = await _prefetchFuture!;
      return Questao.fromJson(jsonMap);
    } catch (e) {
      debugPrint('Erro ao obter questão via prefetch/local: $e');
      rethrow;
    }
  }

  Future<void> _salvarMetricasNoFirebase() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('Nenhum usuário logado! Não foi possível salvar métricas.');
        return;
      }

      final metrics = QuizMetrics.getMetrics();

      // ⚠️ Proteção: evita sobrescrever métricas com zeros acidentais
      if (metrics['answered'] == 0 &&
          metrics['correct'] == 0 &&
          metrics['incorrect'] == 0) {
        debugPrint(
          "Métricas locais estão zeradas — não sobrescrevendo Firebase.",
        );
        return;
      }

      final firestore = FirebaseFirestore.instance;
      final userRef = firestore.collection('users').doc(user.uid);

      await userRef.set({
        'quizMetrics': {
          'answered': metrics['answered'],
          'correct': metrics['correct'],
          'incorrect': metrics['incorrect'],
          'updatedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));

      debugPrint('Métricas salvas no Firebase para UID ${user.uid}');
    } catch (e) {
      debugPrint('Erro ao salvar métricas no Firebase: $e');
    }
  }

  void _verificarResposta(String letra, String correta) {
    if (_alternativaSelecionada != null) return; // evita múltiplas seleções

    // Atualiza métricas locais (in-memory)
    try {
      QuizMetrics.incrementAnswered();
    } catch (e) {
      debugPrint('Erro incrementando contador de respondidas: $e');
    }

    final bool acertou = letra == correta;
    try {
      if (acertou) {
        QuizMetrics.incrementCorrect();
      } else {
        QuizMetrics.incrementIncorrect();
      }
    } catch (e) {
      debugPrint('Erro incrementando contador de acertos/erros: $e');
    }

    setState(() {
      _alternativaSelecionada = letra;
      if (acertou) {
        _feedback = 'Correto! 🎉';
        widget.game.increaseMoney(100);
      } else {
        _feedback = 'Errou! A resposta correta é $correta.';
      }
    });

    // marca quiz como usado localmente (impede reuso nesta fase)
    try {
      markQuizAsUsedLocal();
    } catch (e) {
      debugPrint('Erro marcando quiz como usado: $e');
    }
    _salvarMetricasNoFirebase();
  }

  @override
  void dispose() {
    try {
      // para qualquer áudio gerado pelo backend/openai
      _audioPlayer.stop();
    } catch (_) {}

    _speakingId = null;

    super.dispose();
  }

  Future<void> _speak(String id, String text) async {
    try {
      // Se já está falando esse mesmo ID, então para
      if (_speakingId == id) {
        await _stopSpeak();
        return;
      }

      // Se está falando outra coisa, pare antes
      await _audioPlayer.stop();
      setState(() => _speakingId = id);

      print("[QUIZ] PEDINDO TTS PARA: $text");

      final bytes = await _tts.synthesizeWeb(text);

      if (bytes == null) {
        print("[QUIZ] ERRO: áudio nulo");
        setState(() => _speakingId = null);
        return;
      }

      await _audioPlayer.play(BytesSource(bytes));

      _audioPlayer.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _speakingId = null);
      });
    } catch (e) {
      print("[QUIZ] ERRO AO FALAR: $e");
      setState(() => _speakingId = null);
    }
  }

  Future<void> _stopSpeak() async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}

    if (mounted) {
      setState(() {
        _speakingId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Fundo escurecido
        Positioned.fill(child: Container(color: Colors.black.withOpacity(0.7))),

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
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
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

                        // Pergunta com ícone de megafone
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 137, 83, 41),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  questao.pergunta,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                icon: Icon(
                                  _speakingId == 'q'
                                      ? Icons.volume_off
                                      : Icons.volume_up,
                                  color: const Color.fromARGB(255, 70, 42, 21),
                                ),
                                onPressed: () {
                                  if (_speakingId == 'q') {
                                    _stopSpeak();
                                  } else {
                                    _speak('q', questao.pergunta);
                                  }
                                },

                                tooltip: 'Ouvir pergunta',
                              ),
                            ],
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
                              color: _feedback!.startsWith('Correto')
                                  ? Colors.greenAccent[100]
                                  : Colors.redAccent,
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
                                  widget.musica.resume();
                                } catch (e) {
                                  debugPrint(
                                    'Não foi possível resumir o jogo: $e',
                                  );
                                }
                                widget.game.overlays.remove('quiz_menu');
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 26,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(
                                    255,
                                    129,
                                    193,
                                    97,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color.fromARGB(
                                      255,
                                      37,
                                      108,
                                      40,
                                    ),
                                    width: 3,
                                  ),
                                ),
                                child: const Text(
                                  'Fechar',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                  ),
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
                    offset: isSelected
                        ? const Offset(1, 1)
                        : const Offset(4, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$letra. $texto',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      _speakingId == 'alt_$letra'
                          ? Icons.volume_off
                          : Icons.volume_up,
                      color: const Color.fromARGB(255, 70, 42, 21),
                    ),
                    onPressed: () => _speak('alt_$letra', texto),
                    tooltip: 'Ouvir alternativa $letra',
                  ),
                ],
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

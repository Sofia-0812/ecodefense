import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:openai_tts/openai_tts.dart';

class TtsService {
  final String apiKey;
  OpenaiTTS? _client;

  TtsService(this.apiKey) {
    if (!kIsWeb) {
      _client = OpenaiTTS(apiKey: apiKey);
    }
  }

  //Chama o servidor Node que faz o TTS com a API Key.
  Future<Uint8List?> synthesizeWeb(String text) async {
    final url = Uri.parse("http://localhost:3000/tts");

    print("[WEB TTS] Enviando texto ao backend...");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({"text": text}),
    );

    print("[WEB TTS] Status: ${response.statusCode}");

    //Logs para testar se as requisições estão dando certo ou errado
    if (response.statusCode == 200) {
      print("[WEB TTS] Áudio recebido (${response.bodyBytes.lengthInBytes} bytes)");
      return response.bodyBytes;
    } else {
      print("[WEB TTS] Erro: ${response.body}");
      return null;
    }
  }

  /// MOBILE
  Future<Uint8List?> synthesizeMobile(String text) async {
    try {
      Uint8List? mp3Bytes;
      await _client!.createSpeak(
        text,
        model: OpenaiTTSModel.tts1hd,
        voice: OpenaiTTSVoice.nova,
        onData: (bytes) => mp3Bytes = bytes,
      );
      return mp3Bytes;
    } catch (e) {
      print("Erro TTS Mobile: $e");
      return null;
    }
  }
}

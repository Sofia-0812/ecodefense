import 'package:shared_preferences/shared_preferences.dart';
import 'package:flame_audio/flame_audio.dart';

class MusicManager {
  static final MusicManager _instance = MusicManager._internal();
  factory MusicManager() => _instance;
  MusicManager._internal();

  final AudioPlayer _music = AudioPlayer();
  String? _track;

  // NOVO: Variável para guardar a instância do SharedPreferences
  late SharedPreferences _prefs;

  // NOVO: Chave constante para guardar e ler o volume
  static const String _volumeKey = 'musicVolume';

  Future<void> init() async {
    // NOVO: Inicializa o SharedPreferences primeiro
    _prefs = await SharedPreferences.getInstance();

    await FlameAudio.audioCache.loadAll([
      'music/selectionMenuMusic.mp3',
      'music/mapMusic.mp3',
    ]); //arquivos

    _music.setReleaseMode(ReleaseMode.loop);

    // NOVO: Carrega o volume salvo (ou usa 0.5 como padrão)
    // e aplica-o imediatamente.
    final savedVolume = _prefs.getDouble(_volumeKey) ?? 0.5;
    await setVolume(savedVolume);
  }

  Future<void> playStartMenuMusic() async {
    await _playMusic('startMenuMusic.mp3');
  }

  Future<void> playSelectionMenuMusic() async {
    await _playMusic('selectionMenuMusic.mp3');
  }

  Future<void> playMapMusic() async {
    await _playMusic('mapMusic.mp3');
  }

  Future<void> _playMusic(String track) async {
    if (_track == track) {
      return;
    }

    await _music.stop();
    _track = track;
    // Corrigi um pequeno detalhe aqui: o AssetSource precisa do caminho completo
    // Se os teus ficheiros estão em 'assets/audio/music/', esta linha está correta.
    // Se estão em 'assets/music/', deves mudar para AssetSource('music/$track')
    await _music.play(AssetSource('audio/music/$track'));
  }

  Future<void> pause() async {
    await _music.pause();
  }

  Future<void> resume() async {
    await _music.resume();
  }

  Future<void> stop() async {
    await _music.stop();
    _track = null;
  }

  Future<void> setVolume(double volume) async {
    // Aplica o volume ao player
    await _music.setVolume(volume);

    // NOVO: Salva o volume no SharedPreferences
    await _prefs.setDouble(_volumeKey, volume);
  }

  double getVolume() {
    // Este método agora retorna o volume atual do player,
    // que já está sincronizado com o que foi salvo.
    return _music.volume;
  }
}

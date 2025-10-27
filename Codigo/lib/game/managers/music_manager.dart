import 'package:flame_audio/flame_audio.dart';

class MusicManager {

  static final MusicManager _instance = MusicManager._internal();
  factory MusicManager() => _instance;
  MusicManager._internal();

  final AudioPlayer _music = AudioPlayer();
  String? _track;

  Future<void> init() async{
    await FlameAudio.audioCache.loadAll([
      'music/selectionMenuMusic.mp3',
      'music/mapMusic.mp3'
    ]); //arquivos

    _music.setReleaseMode(ReleaseMode.loop);
  }

  Future<void> playStartMenuMusic() async{
    await _playMusic('startMenuMusic.mp3');
  }

  Future<void> playSelectionMenuMusic() async{
    await _playMusic('selectionMenuMusic.mp3');
  }

  Future<void> playMapMusic() async{
    await _playMusic('mapMusic.mp3');
  }

  Future<void> _playMusic(String track) async {

    if(_track == track){
      return;
    }

    await _music.stop();
    _track = track;
    await _music.play(AssetSource('audio/music/${track}'));

  }

  Future<void> pause() async{
    await _music.pause();
  }

  Future<void> resume() async{
    await _music.resume();
  }

  Future<void> stop() async{
    await _music.stop();
    _track = null;
  }

  Future<void> setVolume(double volume) async{
    await _music.setVolume(volume);
  }

  double getVolume(){
    return _music.volume;
  }

}
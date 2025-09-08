import 'package:flame_audio/flame_audio.dart';

class MusicManager {

  //MusicManager ._internal();
  final bgm = FlameAudio.bgm;

  Future<void> init() async{
    await FlameAudio.audioCache.loadAll([
      'startMenuMusic.mp3',
      'selectionMenuMusic.mp3'
    ]); //arquivos
  }

  Future<void> initMapMusic(int map) async{
    await FlameAudio.audioCache.loadAll(['map$map.mp3']); //arquivos
  }

  Future<void> playStartMenuMusic() async{
    if(bgm.isPlaying){
      await bgm.stop();
    }
    await bgm.play('startMenuMusic.mp3');
  }

  Future<void> playSelectionMenuMusic() async{
    if(bgm.isPlaying){
      await bgm.stop();
    }
    await bgm.play('selectionMenuMusic.mp3');
  }

  Future<void> playMapMusic(int map) async{
    if(bgm.isPlaying){
      await bgm.stop();
    }
    await bgm.play('assets/audio/map$map.mp3');
  }

  Future<void> stop() async{
    await bgm.stop();
  } 

}
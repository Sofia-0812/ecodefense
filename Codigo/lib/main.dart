import 'package:flame/flame.dart';
import 'package:flutter/material.dart';
//import 'game/managers/music_manager.dart';
import 'routes/routes.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  Flame.device.fullScreen();
  Flame.device.setLandscape(); // OBS: No chrome pelo menos ele ainda adapta para a vertical, temos que arrumar, tem que ficar só na horizontal
  //await MusicManager().init();
  runApp(const Main());
}

class Main extends StatelessWidget{

  const Main({super.key});

  @override
  Widget build(BuildContext context){
    return MaterialApp(
      title: 'Ecodefense',
      debugShowCheckedModeBanner: false,
      initialRoute: Routes.home,
      routes: Routes.routes,
    );
  }

}
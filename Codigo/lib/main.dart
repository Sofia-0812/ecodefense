import 'package:ecodefense/game/managers/music_manager.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
//import 'game/managers/music_manager.dart';
import 'routes/routes.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight
  ]);
  await MusicManager().init();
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
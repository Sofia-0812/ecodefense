import 'package:ecodefense/game/managers/music_manager.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ecodefense/game/managers/music_manager.dart';
import 'routes/routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await MusicManager().init();

  await MusicManager().init();

  if (kIsWeb) {
    // Firebase Options para Web
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "***REMOVED***",
        authDomain: "ecodefense-8b1f1.firebaseapp.com",
        projectId: "ecodefense-8b1f1",
        storageBucket: "ecodefense-8b1f1.firebasestorage.app",
        messagingSenderId: "805812068773",
        appId: "1:805812068773:web:08052c67f73e2a5178484c",
        measurementId: "G-BBHPVZLP53",
      ),
    );
  } else {
    // Mobile lê do google-services.json / plist
    await Firebase.initializeApp();
  }

  print('Firebase inicializado!');
  runApp(const Main());
}

class Main extends StatelessWidget {
  const Main({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ecodefense',
      debugShowCheckedModeBanner: false,
      initialRoute: Routes.home,
      routes: Routes.routes,
    );
  }
}

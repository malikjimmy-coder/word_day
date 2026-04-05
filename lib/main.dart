import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/firebase_options.dart';
import 'data/firebase_service.dart';
import 'providers/game_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait-only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // AdMob initialisation
  await MobileAds.instance.initialize();

  // Firebase — errors are caught so the app still works without config
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseService.signInAnonymously();
    FirebaseService.saveFcmToken(); // fire-and-forget
  } catch (_) {
    // App works fully offline without Firebase
  }

  final gp = GameProvider();
  await gp.init();

  runApp(
    ChangeNotifierProvider<GameProvider>.value(
      value: gp,
      child: const WordDayApp(),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'providers/game_provider.dart';
import 'screens/game_screen.dart';
import 'screens/splash_screen.dart';

class WordDayApp extends StatelessWidget {
  const WordDayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gp, _) {
        return MaterialApp(
          title: 'WordDay',
          debugShowCheckedModeBanner: false,
          theme:      AppTheme.light(),
          darkTheme:  AppTheme.dark(),
          themeMode:  gp.isDark ? ThemeMode.dark : ThemeMode.light,
          home: gp.initialized ? const GameScreen() : const SplashScreen(),
        );
      },
    );
  }
}

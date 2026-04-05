import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_day/app.dart';
import 'package:word_day/providers/game_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('WordDay app smoke test', (WidgetTester tester) async {
    final gp = GameProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<GameProvider>.value(
        value: gp,
        child: const WordDayApp(),
      ),
    );

    // Verify splash screen appears while initializing
    expect(find.byType(SizedBox), findsWidgets);
  });
}

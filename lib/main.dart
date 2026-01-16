import 'package:flutter/material.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/screens/game_mode_selection_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ルーレットアプリ',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const GameModeSelectionPage(),
    );
  }
}

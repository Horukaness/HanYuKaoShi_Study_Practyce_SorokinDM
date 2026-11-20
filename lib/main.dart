import 'package:flutter/material.dart';

import 'main_menu.dart';

void main() => runApp(const HanYuKaoShiApp());

class HanYuKaoShiApp extends StatelessWidget {
  const HanYuKaoShiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '汉语考试 (HanYuKaoShi)-Тренажёр',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF98372A)),
      ),
      home: const MainMenu(),
    );
  }
}

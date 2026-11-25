import 'dart:async';

import 'package:flutter/material.dart';

import 'dictionary/local_word_repository.dart';
import 'lessons/local_exercise_result_repository.dart';
import 'main_menu.dart';
import 'storage/app_database.dart';
import 'srs/local_srs_repository.dart';
import 'srs/srs_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HanYuKaoShiApp());
}

class HanYuKaoShiApp extends StatefulWidget {
  const HanYuKaoShiApp({super.key});

  @override
  State<HanYuKaoShiApp> createState() => _HanYuKaoShiAppState();
}

class _HanYuKaoShiAppState extends State<HanYuKaoShiApp> {
  final _database = AppDatabase();
  late final _wordRepository = LocalWordRepository(_database);
  late final _resultRepository = LocalExerciseResultRepository(_database);
  late final _srsRepository = LocalSrsRepository(_database);

  @override
  void dispose() {
    unawaited(_database.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SrsScope(
      repository: _srsRepository,
      child: MaterialApp(
        title: '汉语考试 (HanYuKaoShi)-Тренажёр',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF98372A)),
        ),
        home: MainMenu(
          wordRepository: _wordRepository,
          resultRepository: _resultRepository,
        ),
      ),
    );
  }
}

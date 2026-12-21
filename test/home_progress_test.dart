import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/lessons/lesson_progress.dart';
import 'package:flutter_application_1/lessons/local_lessons.dart';
import 'package:flutter_application_1/profile/home_progress_card.dart';

void main() {
  testWidgets(
    'Home updates on level and lesson changes and ignores old versions',
    (tester) async {
      final levels = StreamController<int?>();
      final results = StreamController<List<CompletedExercise>>();
      addTearDown(levels.close);
      addTearDown(results.close);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeProgressCard(
              levels: levels.stream,
              exercises: results.stream,
            ),
          ),
        ),
      );
      levels.add(null);
      results.add([]);
      await tester.pumpAndSettle();
      expect(find.text('Все уровни'), findsOneWidget);
      expect(
        find.text('Пройдено уроков: 0 из ${localLessons.length}'),
        findsOneWidget,
      );
      final lessons = localLessons.where((l) => l.hskLevel == 1);
      final lesson = lessons.first;
      List<CompletedExercise> completed(String version) => [
        for (final id in lesson.exerciseIds)
          CompletedExercise(
            lessonId: lesson.id,
            exerciseId: id,
            contentVersion: version,
          ),
      ];
      levels.add(1);
      results.add(completed('old'));
      await tester.pumpAndSettle();
      expect(find.text('HSK 1'), findsOneWidget);
      expect(
        find.text('Пройдено уроков: 0 из ${lessons.length}'),
        findsOneWidget,
      );
      results.add([
        ...completed(lesson.contentVersion),
        ...completed(lesson.contentVersion),
      ]);
      await tester.pumpAndSettle();
      expect(
        find.text('Пройдено уроков: 1 из ${lessons.length}'),
        findsOneWidget,
      );
      levels.add(2);
      await tester.pumpAndSettle();
      expect(find.textContaining('Пройдено уроков: 0 из'), findsOneWidget);
    },
  );
}

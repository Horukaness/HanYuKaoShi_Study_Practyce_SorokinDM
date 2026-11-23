import 'package:flutter/material.dart';

import '../dictionary/word_repository.dart';
import 'exercise_result_repository.dart';
import 'lesson_screen.dart';
import 'local_lessons.dart';

class LessonCatalog extends StatefulWidget {
  const LessonCatalog({
    super.key,
    required this.wordRepository,
    required this.resultRepository,
  });

  final WordRepository wordRepository;
  final ExerciseResultRepository resultRepository;

  @override
  State<LessonCatalog> createState() => _LessonCatalogState();
}

class _LessonCatalogState extends State<LessonCatalog> {
  int _hskLevel = 1;

  @override
  Widget build(BuildContext context) {
    final lessons = localLessons.where(
      (lesson) => lesson.hskLevel == _hskLevel,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Уроки HSK 2.0')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final level in [1, 2, 3])
                      ChoiceChip(
                        label: Text('HSK $level'),
                        selected: level == _hskLevel,
                        onSelected: (_) => setState(() => _hskLevel = level),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                for (final lesson in lessons)
                  Card(
                    child: ListTile(
                      title: Text(lesson.title),
                      subtitle: Text(
                        'HSK ${lesson.hskLevel} · Теория и упражнение',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => LessonScreen(
                            lesson: lesson,
                            wordRepository: widget.wordRepository,
                            resultRepository: widget.resultRepository,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

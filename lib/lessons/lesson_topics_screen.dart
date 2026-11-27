import 'package:flutter/material.dart';

import '../dictionary/word_repository.dart';
import 'exercise_result_repository.dart';
import 'lesson_catalog.dart';
import 'thematic_lessons.dart';

class LessonTopicsScreen extends StatelessWidget {
  const LessonTopicsScreen({
    super.key,
    required this.wordRepository,
    required this.resultRepository,
  });

  final WordRepository wordRepository;
  final ExerciseResultRepository resultRepository;

  @override
  Widget build(BuildContext context) {
    final topics = thematicLessons.map((lesson) => lesson.topic!).toSet();
    return Scaffold(
      appBar: AppBar(title: const Text('Тематические задания')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Выберите тему и потренируйтесь в повседневных ситуациях.',
                ),
                const SizedBox(height: 16),
                for (final topic in topics)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.forum_outlined),
                      title: Text(topic),
                      subtitle: Text(
                        'Упражнений: ${thematicLessons.where((lesson) => lesson.topic == topic).fold<int>(0, (count, lesson) => count + lesson.exerciseIds.length)}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => LessonCatalog(
                            topic: topic,
                            wordRepository: wordRepository,
                            resultRepository: resultRepository,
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

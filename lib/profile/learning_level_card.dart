import 'package:flutter/material.dart';

import '../dictionary/word_repository.dart';
import '../lessons/exercise_result_repository.dart';
import '../lessons/lesson_catalog.dart';
import 'learning_profile_repository.dart';

class LearningLevelCard extends StatefulWidget {
  const LearningLevelCard({
    super.key,
    required this.profile,
    required this.words,
    required this.results,
  });
  final LearningProfileRepository profile;
  final WordRepository words;
  final ExerciseResultRepository results;
  @override
  State<LearningLevelCard> createState() => _LearningLevelCardState();
}

class _LearningLevelCardState extends State<LearningLevelCard> {
  late Stream<int?> _level = widget.profile.watchLevel();
  bool _saving = false;
  String? _error;

  Future<void> _select(int level) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.profile.selectLevel(level);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Не удалось сохранить уровень. Повторите выбор.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: StreamBuilder<int?>(
        stream: _level,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Column(
              children: [
                const Text('Не удалось загрузить учебный уровень'),
                TextButton(
                  onPressed: () =>
                      setState(() => _level = widget.profile.watchLevel()),
                  child: const Text('Повторить'),
                ),
              ],
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LinearProgressIndicator();
          }
          final level = snapshot.data;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Учебный уровень',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                level == null ? 'Уровень ещё не выбран' : 'Выбран: HSK $level',
              ),
              const Text(
                'Вы выбираете уровень самостоятельно. Диагностика его не меняет.',
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final value in [1, 2, 3])
                    ChoiceChip(
                      label: Text('HSK $value'),
                      selected: level == value,
                      onSelected: _saving ? null : (_) => _select(value),
                    ),
                ],
              ),
              if (_saving) const LinearProgressIndicator(),
              if (_error != null) Text(_error!),
              if (level != null)
                TextButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => LessonCatalog(
                        wordRepository: widget.words,
                        resultRepository: widget.results,
                        initialLevel: level,
                      ),
                    ),
                  ),
                  child: Text('Открыть уроки HSK $level'),
                ),
            ],
          );
        },
      ),
    ),
  );
}

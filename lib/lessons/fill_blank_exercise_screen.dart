import '../content/learning_text.dart';

import 'package:flutter/material.dart';

import 'exercise_result.dart';
import 'exercise_result_repository.dart';
import 'lesson.dart';

class FillBlankExerciseScreen extends StatefulWidget {
  const FillBlankExerciseScreen({
    super.key,
    required this.lesson,
    required this.resultRepository,
  });

  final Lesson lesson;
  final ExerciseResultRepository resultRepository;

  @override
  State<FillBlankExerciseScreen> createState() =>
      _FillBlankExerciseScreenState();
}

class _FillBlankExerciseScreenState extends State<FillBlankExerciseScreen> {
  String? _selectedAnswer;
  ExerciseResult? _result;
  bool _saving = false;
  bool _saved = false;
  bool _saveFailed = false;

  void _checkAnswer() {
    if (_selectedAnswer == null || _result != null) return;
    setState(() {
      _result = ExerciseResult.forAnswer(widget.lesson, _selectedAnswer!);
    });
    _saveResult();
  }

  Future<void> _saveResult() async {
    if (_saving || _result == null) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.resultRepository.save(_result!);
      if (!mounted) return;
      setState(() => _saved = true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _repeat() {
    setState(() {
      _selectedAnswer = null;
      _result = null;
      _saved = false;
      _saveFailed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.lesson.exercise;
    final result = _result;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Заполнение пропуска')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(exercise.prompt, style: textTheme.titleMedium),
                const SizedBox(height: 16),
                Text(
                  exercise.sentence,
                  locale: const Locale('zh', 'CN'),
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                for (final option in exercise.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      onPressed: result != null
                          ? null
                          : () => setState(() => _selectedAnswer = option),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _selectedAnswer == option
                            ? Theme.of(context).colorScheme.secondaryContainer
                            : null,
                      ),
                      child: Semantics(
                        selected: _selectedAnswer == option,
                        child: Text(option, locale: const Locale('zh', 'CN')),
                      ),
                    ),
                  ),
                if (result == null)
                  FilledButton(
                    onPressed: _selectedAnswer == null ? null : _checkAnswer,
                    child: const Text('Проверить ответ'),
                  )
                else ...[
                  Semantics(
                    liveRegion: true,
                    child: Card.filled(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              result.isCorrect ? 'Верно' : 'Неверно',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              exercise.completedSentence,
                              locale: const Locale('zh', 'CN'),
                              style: textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(learningText(exercise.explanation)),
                            const SizedBox(height: 8),
                            Text(
                              'Правильных ответов: ${result.correctAnswers} из 1',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_saving)
                    const LinearProgressIndicator(
                      semanticsLabel: 'Сохранение результата',
                    ),
                  if (_saved) const Text('Результат сохранён'),
                  if (_saveFailed) ...[
                    const Text('Не удалось сохранить результат'),
                    TextButton(
                      onPressed: _saving ? null : _saveResult,
                      child: const Text('Повторить сохранение'),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _saved && !_saving ? _repeat : null,
                    child: const Text('Повторить упражнение'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

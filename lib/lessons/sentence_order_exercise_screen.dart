import 'package:flutter/material.dart';

import 'exercise_answer.dart';
import 'exercise_result.dart';
import 'exercise_result_panel.dart';
import 'exercise_result_repository.dart';
import 'exercise_type.dart';
import 'lesson.dart';

class SentenceOrderExerciseScreen extends StatefulWidget {
  const SentenceOrderExerciseScreen({
    super.key,
    required this.lesson,
    required this.resultRepository,
  });

  final Lesson lesson;
  final ExerciseResultRepository resultRepository;

  @override
  State<SentenceOrderExerciseScreen> createState() =>
      _SentenceOrderExerciseScreenState();
}

class _SentenceOrderExerciseScreenState
    extends State<SentenceOrderExerciseScreen> {
  final _selectedIndices = <int>[];
  ExerciseResult? _result;

  void _check() {
    final exercise = widget.lesson.sentenceOrderExercise!;
    if (_result != null || !exercise.isComplete(_selectedIndices)) return;
    setState(() {
      _result = ExerciseResult.fromAnswers(
        lesson: widget.lesson,
        exerciseId: exercise.id,
        exerciseType: ExerciseType.sentenceOrder,
        answers: [
          ExerciseAnswer(
            question: exercise.prompt,
            selectedAnswer: _selectedIndices
                .map((index) => exercise.options[index])
                .join(),
            correctAnswer: exercise.correctAnswer,
            explanation: exercise.explanation,
          ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.lesson.sentenceOrderExercise!;
    return Scaffold(
      appBar: AppBar(title: const Text('Составление предложения')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(exercise.prompt),
                const SizedBox(height: 16),
                Text(
                  'Ваше предложение',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (_selectedIndices.isEmpty) const Text('Выберите слова ниже'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final index in _selectedIndices)
                      InputChip(
                        label: Text(exercise.options[index]),
                        onDeleted: _result != null
                            ? null
                            : () => setState(
                                () => _selectedIndices.remove(index),
                              ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (
                      var index = 0;
                      index < exercise.options.length;
                      index++
                    )
                      ActionChip(
                        label: Text(exercise.options[index]),
                        onPressed:
                            _result != null || _selectedIndices.contains(index)
                            ? null
                            : () => setState(() => _selectedIndices.add(index)),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_result == null)
                  FilledButton(
                    onPressed: exercise.isComplete(_selectedIndices)
                        ? _check
                        : null,
                    child: const Text('Проверить предложение'),
                  )
                else
                  ExerciseResultPanel(
                    key: ValueKey(_result!.id),
                    result: _result!,
                    repository: widget.resultRepository,
                    onRepeat: () => setState(() {
                      _selectedIndices.clear();
                      _result = null;
                    }),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

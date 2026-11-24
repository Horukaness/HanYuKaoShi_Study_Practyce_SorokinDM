import 'package:flutter/material.dart';

import 'exercise_answer.dart';
import 'exercise_result.dart';
import 'exercise_result_panel.dart';
import 'exercise_result_repository.dart';
import 'exercise_type.dart';
import 'lesson.dart';

class MatchingExerciseScreen extends StatefulWidget {
  const MatchingExerciseScreen({
    super.key,
    required this.lesson,
    required this.resultRepository,
  });

  final Lesson lesson;
  final ExerciseResultRepository resultRepository;

  @override
  State<MatchingExerciseScreen> createState() => _MatchingExerciseScreenState();
}

class _MatchingExerciseScreenState extends State<MatchingExerciseScreen> {
  final _answers = <int, String>{};
  ExerciseResult? _result;

  void _check() {
    final exercise = widget.lesson.matchingExercise!;
    if (_result != null || !exercise.isComplete(_answers)) return;
    setState(() {
      _result = ExerciseResult.fromAnswers(
        lesson: widget.lesson,
        exerciseId: exercise.id,
        exerciseType: ExerciseType.matching,
        answers: [
          for (var index = 0; index < exercise.questions.length; index++)
            ExerciseAnswer(
              question: exercise.questions[index].text,
              selectedAnswer: _answers[index]!,
              correctAnswer: exercise.questions[index].correctAnswer,
              explanation: exercise.questions[index].explanation,
            ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.lesson.matchingExercise!;
    return Scaffold(
      appBar: AppBar(title: const Text('Вопросы и ответы')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Подберите ответ к каждому вопросу. Каждый ответ используется один раз.',
                ),
                for (
                  var index = 0;
                  index < exercise.questions.length;
                  index++
                ) ...[
                  const SizedBox(height: 16),
                  Text(
                    exercise.questions[index].text,
                    style: Theme.of(context).textTheme.titleMedium,
                    locale: const Locale('zh', 'CN'),
                  ),
                  DropdownButtonFormField<String>(
                    key: ValueKey('answer-$index-${_answers[index]}'),
                    initialValue: _answers[index],
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Ответ ${index + 1}',
                      suffixIcon: _result == null && _answers[index] != null
                          ? IconButton(
                              tooltip: 'Очистить ответ ${index + 1}',
                              onPressed: () =>
                                  setState(() => _answers.remove(index)),
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                    ),
                    items: [
                      for (final option in exercise.answerOptions)
                        DropdownMenuItem(
                          value: option,
                          enabled:
                              _answers[index] == option ||
                              !_answers.values.contains(option),
                          child: Text(option, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: _result != null
                        ? null
                        : (answer) {
                            if (answer != null) {
                              setState(() => _answers[index] = answer);
                            }
                          },
                  ),
                ],
                const SizedBox(height: 16),
                if (_result == null)
                  FilledButton(
                    onPressed: exercise.isComplete(_answers) ? _check : null,
                    child: const Text('Проверить ответы'),
                  )
                else
                  ExerciseResultPanel(
                    key: ValueKey(_result!.id),
                    result: _result!,
                    repository: widget.resultRepository,
                    onRepeat: () => setState(() {
                      _answers.clear();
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

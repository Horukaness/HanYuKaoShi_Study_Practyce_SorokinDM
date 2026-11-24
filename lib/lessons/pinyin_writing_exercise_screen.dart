import 'package:flutter/material.dart';

import 'exercise_answer.dart';
import 'exercise_result.dart';
import 'exercise_result_panel.dart';
import 'exercise_result_repository.dart';
import 'exercise_type.dart';
import 'lesson.dart';

class PinyinWritingExerciseScreen extends StatefulWidget {
  const PinyinWritingExerciseScreen({
    super.key,
    required this.lesson,
    required this.resultRepository,
  });

  final Lesson lesson;
  final ExerciseResultRepository resultRepository;

  @override
  State<PinyinWritingExerciseScreen> createState() =>
      _PinyinWritingExerciseScreenState();
}

class _PinyinWritingExerciseScreenState
    extends State<PinyinWritingExerciseScreen> {
  final _answerController = TextEditingController();
  ExerciseResult? _result;

  @override
  void initState() {
    super.initState();
    _answerController.addListener(_answerChanged);
  }

  void _answerChanged() => setState(() {});

  bool get _canCheck {
    final value = _answerController.value;
    return _result == null &&
        value.text.trim().isNotEmpty &&
        !(value.isComposingRangeValid && !value.composing.isCollapsed);
  }

  void _check() {
    if (!_canCheck) return;
    final exercise = widget.lesson.pinyinWritingExercise!;
    FocusScope.of(context).unfocus();
    setState(() {
      _result = ExerciseResult.fromAnswers(
        lesson: widget.lesson,
        exerciseId: exercise.id,
        exerciseType: ExerciseType.pinyinWriting,
        answers: [
          ExerciseAnswer(
            question: '${exercise.sentence} (${exercise.pinyin})',
            selectedAnswer: _answerController.text.trim(),
            correctAnswer: exercise.correctAnswer,
            explanation: exercise.explanation,
          ),
        ],
      );
    });
  }

  @override
  void dispose() {
    _answerController.removeListener(_answerChanged);
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.lesson.pinyinWritingExercise!;
    return Scaffold(
      appBar: AppBar(title: const Text('Иероглиф по пиньиню')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Введите пропущенный иероглиф по пиньиню.'),
                const SizedBox(height: 16),
                Text(
                  exercise.sentence,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(
                  exercise.pinyin,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _answerController,
                  readOnly: _result != null,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Иероглиф',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _check(),
                ),
                const SizedBox(height: 16),
                if (_result == null)
                  FilledButton(
                    onPressed: _canCheck ? _check : null,
                    child: const Text('Проверить ответ'),
                  )
                else
                  ExerciseResultPanel(
                    key: ValueKey(_result!.id),
                    result: _result!,
                    repository: widget.resultRepository,
                    onRepeat: () => setState(() {
                      _result = null;
                      _answerController.clear();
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

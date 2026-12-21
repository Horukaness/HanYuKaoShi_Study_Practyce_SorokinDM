import '../content/learning_text.dart';

import 'package:flutter/material.dart';

import 'exercise_result.dart';
import 'exercise_result_repository.dart';

class ExerciseResultPanel extends StatefulWidget {
  const ExerciseResultPanel({
    super.key,
    required this.result,
    required this.repository,
    required this.onRepeat,
    this.onSaved,
  });

  final ExerciseResult result;
  final ExerciseResultRepository repository;
  final VoidCallback onRepeat;
  final ValueChanged<ExerciseResult>? onSaved;

  @override
  State<ExerciseResultPanel> createState() => _ExerciseResultPanelState();
}

class _ExerciseResultPanelState extends State<ExerciseResultPanel> {
  bool _saving = true;
  bool _saved = false;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    _save();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.repository.save(widget.result);
      if (mounted) {
        setState(() => _saved = true);
        widget.onSaved?.call(widget.result);
      }
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Card.filled(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.isCorrect
                        ? 'Верно'
                        : result.totalQuestions == 1
                        ? 'Неверно'
                        : 'Есть ошибки',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Правильных ответов: ${result.correctAnswers} из ${result.totalQuestions}',
                  ),
                  for (final answer in result.answerDetails) ...[
                    const Divider(),
                    Text(answer.question),
                    Text('Ваш ответ: ${answer.selectedAnswer}'),
                    Text('Правильный ответ: ${answer.correctAnswer}'),
                    if (answer.explanation.isNotEmpty)
                      Text(learningText(answer.explanation)),
                  ],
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
            onPressed: _saving ? null : _save,
            child: const Text('Повторить сохранение'),
          ),
        ],
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _saved && !_saving ? widget.onRepeat : null,
          child: const Text('Повторить упражнение'),
        ),
      ],
    );
  }
}

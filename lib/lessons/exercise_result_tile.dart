import 'package:flutter/material.dart';

import 'exercise_result.dart';
import 'exercise_result_screen.dart';
import 'exercise_result_format.dart';

class ExerciseResultTile extends StatelessWidget {
  const ExerciseResultTile({
    super.key,
    required this.result,
    this.showLesson = false,
  });

  final ExerciseResult result;
  final bool showLesson;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        result.isCorrect ? Icons.check_circle_outline : Icons.cancel_outlined,
      ),
      title: Text(
        'Правильных ответов: ${result.correctAnswers} из ${result.totalQuestions}',
      ),
      subtitle: Text(
        [
          result.kind.label,
          if (showLesson) lessonTitleFor(result.lessonId),
          result.exerciseType.label,
          formatAttemptDate(result.completedAt),
        ].join('\n'),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => ExerciseResultScreen(result: result)),
      ),
    );
  }
}

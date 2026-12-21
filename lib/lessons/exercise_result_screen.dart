import '../content/learning_text.dart';
import '../exams/exam_result_screen.dart';

import 'package:flutter/material.dart';

import 'exercise_result.dart';
import 'exercise_result_format.dart';
import 'exercise_type.dart';
import '../exams/reading_result_screen.dart';

class ExerciseResultScreen extends StatelessWidget {
  const ExerciseResultScreen({super.key, required this.result});

  final ExerciseResult result;

  @override
  Widget build(BuildContext context) {
    if (result.exerciseType == ExerciseType.mockExam ||
        result.exerciseType == ExerciseType.examSection) {
      return ExamSavedResultScreen(attemptId: result.id);
    }
    if (result.exerciseType == ExerciseType.readingExam) {
      return ReadingResultScreen(result: result);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Разбор попытки')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  lessonTitleFor(result.lessonId),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(result.exerciseType.label),
                Text(formatAttemptDate(result.completedAt)),
                const SizedBox(height: 12),
                Text(
                  'Правильных ответов: ${result.correctAnswers} из ${result.totalQuestions}',
                ),
                for (final answer in result.answerDetails)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            answer.isCorrect ? 'Верно' : 'Ошибка',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(answer.question),
                          const SizedBox(height: 8),
                          Text('Ваш ответ: ${answer.selectedAnswer}'),
                          Text('Правильный ответ: ${answer.correctAnswer}'),
                          if (answer.explanation.isNotEmpty)
                            Text(learningText(answer.explanation)),
                        ],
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

import 'package:uuid/uuid.dart';

import '../lessons/exercise_answer.dart';
import '../lessons/exercise_result.dart';
import '../lessons/exercise_type.dart';

class PracticeTask {
  const PracticeTask({
    required this.id,
    required this.hskLevel,
    required this.title,
    required this.prompt,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    required this.type,
    this.audioAsset,
    this.translation = '',
  });

  final String id;
  final int hskLevel;
  final String title;
  final String prompt;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final ExerciseType type;
  final String? audioAsset;
  final String translation;
  static const contentVersion = 'practice-v1';

  ExerciseResult answer(String selected) {
    if (!options.contains(selected)) throw ArgumentError.value(selected);
    return ExerciseResult(
      id: const Uuid().v4(),
      lessonId: id,
      exerciseId: id,
      contentVersion: contentVersion,
      selectedAnswer: selected,
      correctAnswer: correctAnswer,
      completedAt: DateTime.now().toUtc(),
      exerciseType: type,
      answers: [
        ExerciseAnswer(
          question: prompt,
          selectedAnswer: selected,
          correctAnswer: correctAnswer,
          explanation: '$translation\n$explanation'.trim(),
        ),
      ],
    );
  }
}

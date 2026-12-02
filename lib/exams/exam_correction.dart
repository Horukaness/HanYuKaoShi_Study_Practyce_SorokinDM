import 'package:uuid/uuid.dart';

class ExamCorrection {
  const ExamCorrection({
    required this.id,
    required this.sourceResultId,
    required this.questionId,
    required this.selectedIndex,
    required this.answeredAt,
  });

  factory ExamCorrection.forAnswer({
    required String sourceResultId,
    required String questionId,
    required int selectedIndex,
  }) => ExamCorrection(
    id: const Uuid().v4(),
    sourceResultId: sourceResultId,
    questionId: questionId,
    selectedIndex: selectedIndex,
    answeredAt: DateTime.now().toUtc(),
  );

  final String id;
  final String sourceResultId;
  final String questionId;
  final int selectedIndex;
  final DateTime answeredAt;
}

class ExamReviewProgress {
  ExamReviewProgress({required Set<String> mastered, required this.attempts})
    : mastered = Set.unmodifiable(mastered);
  final Set<String> mastered;
  final int attempts;
}

import 'package:uuid/uuid.dart';

class ReadingCorrection {
  const ReadingCorrection({
    required this.id,
    required this.sourceResultId,
    required this.questionId,
    required this.selectedIndex,
    required this.answeredAt,
  });

  factory ReadingCorrection.forAnswer({
    required String sourceResultId,
    required String questionId,
    required int selectedIndex,
  }) => ReadingCorrection(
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

class ReadingReviewProgress {
  ReadingReviewProgress({required Set<String> mastered, required this.attempts})
    : mastered = Set.unmodifiable(mastered);
  final Set<String> mastered;
  final int attempts;
}

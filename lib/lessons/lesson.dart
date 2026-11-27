import 'fill_blank_exercise.dart';
import 'matching_exercise.dart';
import 'pinyin_writing_exercise.dart';
import 'sentence_order_exercise.dart';

class Lesson {
  const Lesson({
    required this.id,
    required this.hskLevel,
    required this.title,
    required this.theory,
    required this.wordIds,
    required this.exercise,
    required this.contentVersion,
    this.matchingExercise,
    this.sentenceOrderExercise,
    this.pinyinWritingExercise,
    this.topic,
  });

  final String id;
  final int hskLevel;
  final String title;
  final List<String> theory;
  final List<String> wordIds;
  final FillBlankExercise exercise;
  final String contentVersion;
  final MatchingExercise? matchingExercise;
  final SentenceOrderExercise? sentenceOrderExercise;
  final PinyinWritingExercise? pinyinWritingExercise;
  final String? topic;

  List<String> get exerciseIds => [
    exercise.id,
    if (matchingExercise case final exercise?) exercise.id,
    if (sentenceOrderExercise case final exercise?) exercise.id,
    if (pinyinWritingExercise case final exercise?) exercise.id,
  ];
}

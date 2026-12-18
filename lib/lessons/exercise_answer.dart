class ExerciseAnswer {
  const ExerciseAnswer({
    required this.question,
    required this.selectedAnswer,
    required this.correctAnswer,
    this.explanation = '',
    this.sourceResultId,
    this.accepted,
    this.questionId,
    this.part,
    this.options,
    this.unanswered,
    this.selectedOptionId,
  });

  factory ExerciseAnswer.fromJson(Map<String, dynamic> json) => ExerciseAnswer(
    question: json['question'] as String,
    selectedAnswer: json['selectedAnswer'] as String,
    correctAnswer: json['correctAnswer'] as String,
    explanation: json['explanation'] as String? ?? '',
    sourceResultId: json['sourceResultId'] as String?,
    accepted: json['accepted'] as bool?,
    questionId: json['questionId'] as String?,
    part: json['part'] as int?,
    options: json['options'] == null
        ? null
        : List<String>.unmodifiable(json['options'] as List),
    unanswered: json['unanswered'] as bool?,
    selectedOptionId: json['selectedOptionId'] as String?,
  );

  final String question;
  final String selectedAnswer;
  final String correctAnswer;
  final String explanation;
  final String? sourceResultId;
  final bool? accepted;
  final String? questionId;
  final int? part;
  final List<String>? options;
  final bool? unanswered;
  final String? selectedOptionId;

  bool get isCorrect => accepted ?? selectedAnswer == correctAnswer;

  Map<String, dynamic> toJson() => {
    'question': question,
    'selectedAnswer': selectedAnswer,
    'correctAnswer': correctAnswer,
    'explanation': explanation,
    if (sourceResultId != null) 'sourceResultId': sourceResultId,
    if (accepted != null) 'accepted': accepted,
    if (questionId != null) 'questionId': questionId,
    if (part != null) 'part': part,
    if (options != null) 'options': options,
    if (unanswered != null) 'unanswered': unanswered,
    if (selectedOptionId != null) 'selectedOptionId': selectedOptionId,
  };
}

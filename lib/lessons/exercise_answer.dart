class ExerciseAnswer {
  const ExerciseAnswer({
    required this.question,
    required this.selectedAnswer,
    required this.correctAnswer,
    this.explanation = '',
  });

  factory ExerciseAnswer.fromJson(Map<String, dynamic> json) => ExerciseAnswer(
    question: json['question'] as String,
    selectedAnswer: json['selectedAnswer'] as String,
    correctAnswer: json['correctAnswer'] as String,
    explanation: json['explanation'] as String? ?? '',
  );

  final String question;
  final String selectedAnswer;
  final String correctAnswer;
  final String explanation;

  bool get isCorrect => selectedAnswer == correctAnswer;

  Map<String, String> toJson() => {
    'question': question,
    'selectedAnswer': selectedAnswer,
    'correctAnswer': correctAnswer,
    'explanation': explanation,
  };
}

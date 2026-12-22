import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/exams/exam_paper.dart';
import 'package:flutter_application_1/exams/exam_question_view.dart';

void main() {
  testWidgets('Exam shows each option once and keeps distinct prompt images', (
    tester,
  ) async {
    const apple = 'assets/exams/images/apple.png';
    const book = 'assets/exams/images/book.png';
    const cat = 'assets/exams/images/cat.png';
    Future<void> check(String prompt, List<String> expected) async {
      final question = ExamQuestion(
        id: 'listening',
        section: ExamSection.listening,
        part: 2,
        instruction: 'Выберите картинку',
        prompt: '',
        image: prompt,
        options: const [
          ExamOption(text: 'A', image: apple),
          ExamOption(text: 'B', image: book),
        ],
        correctIndex: 1,
        explanation: '',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ExamQuestionView(question: question),
            ),
          ),
        ),
      );
      expect(
        tester.widgetList<ExamImage>(find.byType(ExamImage)).map((e) => e.path),
        expected,
      );
    }

    await check(apple, [apple, book]);
    await check(book, [apple, book]);
    await check(cat, [cat, apple, book]);
  });
}

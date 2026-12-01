import 'package:flutter/material.dart';

import 'exam_repository.dart';
import 'exam_session.dart';

class ExamSavedResultScreen extends StatefulWidget {
  const ExamSavedResultScreen({super.key, required this.attemptId});
  final String attemptId;
  @override
  State<ExamSavedResultScreen> createState() => _ExamSavedResultScreenState();
}

class _ExamSavedResultScreenState extends State<ExamSavedResultScreen> {
  Future<ExamSession?>? _loading;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loading ??= ExamStoreScope.of(context).load(widget.attemptId);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ExamSession?>(
    future: _loading,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError ||
          snapshot.data == null ||
          !snapshot.data!.isFinished) {
        return Scaffold(
          appBar: AppBar(title: const Text('Результат экзамена')),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Не удалось загрузить сохранённую попытку.'),
                TextButton(
                  onPressed: () => setState(
                    () =>
                        _loading = ExamStoreScope.of(context)
                            .load(widget.attemptId),
                  ),
                  child: const Text('Повторить'),
                ),
              ],
            ),
          ),
        );
      }
      return ExamResultScreen(session: snapshot.data!);
    },
  );
}

class ExamResultScreen extends StatelessWidget {
  const ExamResultScreen({super.key, required this.session});
  final ExamSession session;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Результат экзамена')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                session.paper.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                'Учебный балл: ${session.score.toStringAsFixed(0)} из ${session.maximum}',
              ),
              Text(
                'Правильных ответов: ${session.result.correctAnswers} из ${session.paper.questions.length}',
              ),
              for (final section in session.scores)
                ListTile(
                  title: Text(section.section.label),
                  subtitle: Text(
                    '${section.correct} из ${section.total} · ${section.score.toStringAsFixed(0)} из ${section.maximum} баллов',
                  ),
                ),
              const Text(
                'По 100 баллов за раздел, с равным весом заданий. Это тренировочная оценка.',
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

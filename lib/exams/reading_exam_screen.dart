import 'package:flutter/material.dart';

import '../lessons/exercise_result.dart';
import '../lessons/exercise_result_repository.dart';
import '../lessons/exercise_result_tile.dart';
import 'hsk1_reading.dart';
import 'reading_session.dart';
import 'reading_draft_repository.dart';
import 'reading_attempt_screen.dart';

class ReadingExamScreen extends StatefulWidget {
  const ReadingExamScreen({
    super.key,
    required this.results,
    required this.drafts,
  });
  final ExerciseResultRepository results;
  final ReadingDraftRepository drafts;

  @override
  State<ReadingExamScreen> createState() => _ReadingExamScreenState();
}

class _ReadingExamScreenState extends State<ReadingExamScreen> {
  late var _history = widget.results.watchForLesson(hsk1ReadingId);

  late Future<ReadingSession?> _draft = widget.drafts.load();
  bool _opening = false;
  String? _openError;

  Future<void> _open(ReadingSession? pending) async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _openError = null;
    });
    try {
      final session = pending ?? ReadingSession();
      if (pending == null) await widget.drafts.save(session);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => ReadingAttemptScreen(
            results: widget.results,
            drafts: widget.drafts,
            session: session,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _openError = 'Не удалось открыть попытку. Повторите действие.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _opening = false;
          _draft = widget.drafts.load();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('HSK 1 · Чтение')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Четыре части · 20 заданий · 17 минут',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          const Text(
            'Сопоставление слов и картинок, выбор картинки к предложению, '
            'ответы на вопросы и заполнение пропусков. Можно возвращаться к заданиям '
            'и менять ответы. По окончании времени ответы отправляются автоматически. '
            'Сворачивание приложения не останавливает таймер.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Это отдельная тренировка чтения по структуре HSK 2.0. '
            'Задания составлены для приложения, картинки представлены пиктограммами. '
            'За каждый верный ответ начисляется 5 учебных баллов из 100. '
            'Этот результат не является официальной оценкой HSK. '
            'Ответы и открытое задание сохраняются автоматически. После закрытия приложения таймер продолжает идти.',
          ),
          const SizedBox(height: 16),
          FutureBuilder<ReadingSession?>(
            future: _draft,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Column(
                  children: [
                    const Text(
                      'Не удалось загрузить сохранённую попытку. Данные не удалены.',
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _draft = widget.drafts.load()),
                      child: const Text('Повторить загрузку'),
                    ),
                  ],
                );
              }
              if (snapshot.connectionState != ConnectionState.done) {
                return const LinearProgressIndicator();
              }
              final pending = snapshot.data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (pending != null)
                    Text(
                      'Сохранённая попытка: ${pending.answeredCount} из 20 ответов.',
                    ),
                  if (_openError != null) Text(_openError!),
                  FilledButton(
                    onPressed: _opening ? null : () => _open(pending),
                    child: Text(
                      pending == null ? 'Начать чтение' : 'Продолжить попытку',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Последние попытки',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          StreamBuilder<List<ExerciseResult>>(
            stream: _history,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Column(
                  children: [
                    const Text('Не удалось загрузить историю.'),
                    TextButton(
                      onPressed: () => setState(() {
                        _history = widget.results.watchForLesson(hsk1ReadingId);
                      }),
                      child: const Text('Обновить'),
                    ),
                  ],
                );
              }
              if (!snapshot.hasData) return const LinearProgressIndicator();
              if (snapshot.data!.isEmpty) {
                return const Text('Попыток пока нет.');
              }
              return Column(
                children: [
                  for (final result in snapshot.data!)
                    ExerciseResultTile(result: result),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}

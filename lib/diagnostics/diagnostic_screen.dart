import 'package:flutter/material.dart';

import 'dart:io';

import '../content/content_scope.dart';
import '../content/installed_catalog.dart';

import 'package:flutter/services.dart';

import '../dictionary/word_repository.dart';
import '../lessons/exercise_result_format.dart';
import '../lessons/exercise_result_repository.dart';
import '../lessons/lesson_catalog.dart';
import 'diagnostic_attempt.dart';
import 'diagnostic_question.dart';
import 'diagnostic_repository.dart';
import 'diagnostic_session_screen.dart';
import 'diagnostic_result_screen.dart';
import 'local_diagnostic_questions.dart';
import 'diagnostic_session.dart';
import 'diagnostic_draft_repository.dart';

Future<void> verifyDiagnosticMaterials({
  AssetBundle? assets,
  List<DiagnosticQuestion>? questions,
}) async {
  final paper = questions ?? diagnosticQuestions;
  validateDiagnosticQuestions(paper);
  final bundle = assets ?? rootBundle;
  final paths = paper
      .map((question) => question.audioAsset)
      .whereType<String>()
      .toSet();
  await Future.wait(
    paths.map((path) async {
      final data = Uri.tryParse(path)?.scheme == 'file'
          ? ByteData.sublistView(
              await File.fromUri(Uri.parse(path)).readAsBytes(),
            )
          : await bundle.load('assets/$path');
      if (data.lengthInBytes == 0) {
        throw const FormatException('Пустая аудиозапись');
      }
    }),
  );
}

class DiagnosticScreen extends StatefulWidget {
  const DiagnosticScreen({
    super.key,
    required this.repository,
    required this.drafts,
    required this.words,
    required this.results,
  });
  final DiagnosticRepository repository;
  final DiagnosticDraftRepository drafts;
  final WordRepository words;
  final ExerciseResultRepository results;

  @override
  State<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends State<DiagnosticScreen> {
  late Stream<List<DiagnosticAttempt>> _history;
  late Future<DiagnosticSession?> _draft;
  int _limit = 20;
  bool _starting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _draft = widget.drafts.load();
    _history = widget.repository.watchHistory(limit: _limit + 1);
  }

  void _openLessons(BuildContext routeContext, int level) =>
      Navigator.of(routeContext).push<void>(
        MaterialPageRoute(
          builder: (_) => LessonCatalog(
            wordRepository: widget.words,
            resultRepository: widget.results,
            initialLevel: level,
          ),
        ),
      );

  Future<void> _start() async {
    if (_starting) return;
    final content = ContentScope.read(context);
    final catalog = content?.catalog;
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      final pending = await widget.drafts.load();
      final session =
          pending ??
          DiagnosticSession(
            questions: _hasDiagnostic(catalog)
                ? catalog!.diagnostics
                : createDiagnosticPaper(),
            contentVersion: _hasDiagnostic(catalog)
                ? catalog!.versionId
                : diagnosticContentVersion,
          );
      if (!session.isFinished) {
        await content?.verifyFiles(
          session.questions
              .map((question) => question.audioAsset)
              .whereType<String>(),
        );
        await verifyDiagnosticMaterials(questions: session.questions);
      }
      if (pending == null) await widget.drafts.save(session);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (routeContext) => DiagnosticSessionScreen(
            session: session,
            drafts: widget.drafts,
            repository: widget.repository,
            onOpenLessons: (level) => _openLessons(routeContext, level),
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Не удалось открыть диагностику. Сохранённые данные не удалены. Повторите попытку.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _starting = false;
          _draft = widget.drafts.load();
        });
      }
    }
  }

  bool _hasDiagnostic(InstalledCatalog? catalog) {
    if (catalog == null) return false;
    try {
      validateDiagnosticQuestions(catalog.diagnostics);
      return true;
    } on FormatException {
      return false;
    }
  }

  Future<void> _showSources() async {
    try {
      final text = await rootBundle.loadString(
        'assets/audio/DIAGNOSTIC_SOURCES.txt',
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Источники материалов'),
          content: SingleChildScrollView(child: SelectableText(text)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Закрыть'),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось загрузить источники')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Входная диагностика')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'С чего начать изучение?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Text(
                '18 вопросов: лексика, грамматика и аудирование HSK 1–3. На каждом уровне — по два вопроса на каждый навык.',
              ),
              const SizedBox(height: 12),
              const Text(
                'Ограничения времени нет. Можно вернуться к предыдущему вопросу. Если ответ неизвестен, нажмите «Не знаю». Перевод и объяснения появятся после завершения.',
              ),
              const Text(
                'Записи доступны без интернета. Прослушивайте каждую запись до конца. Результат поможет выбрать уроки, но не заменяет официальный экзамен HSK.',
              ),
              ExpansionTile(
                title: const Text('Правило рекомендации'),
                children: const [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(diagnosticRuleDescription),
                  ),
                ],
              ),
              const Text(
                'Ответы сохраняются автоматически. После выхода можно продолжить с того же вопроса.',
              ),
              FutureBuilder<DiagnosticSession?>(
                future: _draft,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Column(
                      children: [
                        const Text(
                          'Не удалось загрузить сохранённую диагностику. Данные не удалены.',
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            _draft = widget.drafts.load();
                          }),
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
                          'Сохранённая попытка: ${pending.answeredCount} из ${pending.questions.length}.',
                        ),
                      FilledButton(
                        onPressed: _starting ? null : _start,
                        child: Text(
                          pending == null
                              ? 'Начать диагностику'
                              : pending.isFinished
                              ? 'Сохранить результат'
                              : 'Продолжить диагностику',
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (_starting)
                const LinearProgressIndicator(
                  semanticsLabel: 'Подготовка диагностики',
                ),
              if (_error != null) Text(_error!),
              TextButton(
                onPressed: _showSources,
                child: const Text('Источники материалов'),
              ),
              const SizedBox(height: 24),
              Text(
                'История диагностики',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              StreamBuilder<List<DiagnosticAttempt>>(
                stream: _history,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Column(
                      children: [
                        const Text('Не удалось загрузить историю диагностики'),
                        TextButton(
                          onPressed: () => setState(
                            () => _history = widget.repository.watchHistory(
                              limit: _limit + 1,
                            ),
                          ),
                          child: const Text('Повторить загрузку'),
                        ),
                      ],
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final attempts = snapshot.data!;
                  return Column(
                    children: [
                      if (attempts.isEmpty)
                        const Text('Диагностика ещё не пройдена'),
                      for (final attempt in attempts.take(_limit))
                        Card(
                          child: ListTile(
                            title: Text(
                              'Рекомендация: HSK ${attempt.recommendedLevel}',
                            ),
                            subtitle: Text(
                              '${attempt.correct} из ${attempt.responses.length} · ${formatAttemptDate(attempt.completedAt)}',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (routeContext) =>
                                    DiagnosticResultScreen(
                                      attempt: attempt,
                                      onOpenLessons: (level) =>
                                          _openLessons(routeContext, level),
                                    ),
                              ),
                            ),
                          ),
                        ),
                      if (attempts.length > _limit)
                        TextButton(
                          onPressed: () => setState(() {
                            _limit += 20;
                            _history = widget.repository.watchHistory(
                              limit: _limit + 1,
                            );
                          }),
                          child: const Text('Показать ещё'),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

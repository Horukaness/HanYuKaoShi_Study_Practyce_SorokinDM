import 'package:flutter/material.dart';

import '../dictionary/dictionary_screen.dart';
import '../dictionary/dictionary_word_tile.dart';
import '../dictionary/word.dart';
import '../dictionary/word_repository.dart';
import 'exercise_result.dart';
import 'exercise_result_repository.dart';
import 'exercise_result_tile.dart';
import 'fill_blank_exercise_screen.dart';
import 'lesson.dart';
import 'matching_exercise_screen.dart';
import 'sentence_order_exercise_screen.dart';
import 'pinyin_writing_exercise_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.lesson,
    required this.wordRepository,
    required this.resultRepository,
  });

  final Lesson lesson;
  final WordRepository wordRepository;
  final ExerciseResultRepository resultRepository;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late Future<List<Word>> _words;
  late Stream<List<ExerciseResult>> _results;

  @override
  void initState() {
    super.initState();
    _words = widget.wordRepository.getWords();
    _results = widget.resultRepository.watchForLesson(widget.lesson.id);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Урок HSK ${widget.lesson.hskLevel}')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(widget.lesson.title, style: textTheme.headlineSmall),
                const SizedBox(height: 16),
                for (final paragraph in widget.lesson.theory)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(paragraph, style: textTheme.bodyLarge),
                  ),
                if (widget.lesson.wordIds.isNotEmpty) ...[
                  Text('Слова урока', style: textTheme.titleMedium),
                  FutureBuilder<List<Word>>(
                    future: _words,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final words = [
                        for (final id in widget.lesson.wordIds)
                          ...?snapshot.data?.where((word) => word.id == id),
                      ];
                      return Column(
                        children: [
                          for (var index = 0; index < words.length; index++)
                            DictionaryWordTile(
                              word: words[index],
                              onTap: () => Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => DictionaryScreen(
                                    title: 'Слова урока',
                                    words: words,
                                    initialWordIndex: index,
                                  ),
                                ),
                              ),
                            ),
                          if (snapshot.hasError ||
                              words.length != widget.lesson.wordIds.length) ...[
                            const Text('Не удалось загрузить все слова урока'),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _words = widget.wordRepository.getWords();
                                });
                              },
                              child: const Text('Повторить загрузку'),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => FillBlankExerciseScreen(
                        lesson: widget.lesson,
                        resultRepository: widget.resultRepository,
                      ),
                    ),
                  ),
                  child: const Text('Начать упражнение'),
                ),
                if (widget.lesson.matchingExercise != null)
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => MatchingExerciseScreen(
                          lesson: widget.lesson,
                          resultRepository: widget.resultRepository,
                        ),
                      ),
                    ),
                    child: const Text('Сопоставить вопросы и ответы'),
                  ),
                if (widget.lesson.sentenceOrderExercise != null)
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => SentenceOrderExerciseScreen(
                          lesson: widget.lesson,
                          resultRepository: widget.resultRepository,
                        ),
                      ),
                    ),
                    child: const Text('Собрать предложение'),
                  ),
                if (widget.lesson.pinyinWritingExercise != null)
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => PinyinWritingExerciseScreen(
                          lesson: widget.lesson,
                          resultRepository: widget.resultRepository,
                        ),
                      ),
                    ),
                    child: const Text('Написать иероглиф по пиньиню'),
                  ),
                const SizedBox(height: 24),
                Text('Последние попытки', style: textTheme.titleMedium),
                StreamBuilder<List<ExerciseResult>>(
                  stream: _results,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Column(
                        children: [
                          const Text('Не удалось загрузить результаты'),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _results = widget.resultRepository
                                    .watchForLesson(widget.lesson.id);
                              });
                            },
                            child: const Text('Повторить загрузку результатов'),
                          ),
                        ],
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.data!.isEmpty) {
                      return const Text('Попыток пока нет');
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
        ),
      ),
    );
  }
}

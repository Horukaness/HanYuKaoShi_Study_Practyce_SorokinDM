import 'package:flutter/material.dart';

import 'srs_date_format.dart';
import 'srs_overview.dart';
import 'srs_repository.dart';
import 'srs_review.dart';
import 'srs_review_item.dart';
import '../characters/character_trainer_screen.dart';

class SrsSessionScreen extends StatefulWidget {
  const SrsSessionScreen({
    super.key,
    required this.items,
    required this.repository,
  });

  final List<SrsReviewItem> items;
  final SrsRepository repository;

  @override
  State<SrsSessionScreen> createState() => _SrsSessionScreenState();
}

class _SrsSessionScreenState extends State<SrsSessionScreen> {
  int _index = 0;
  bool _answerVisible = false;
  bool _saving = false;
  bool _failed = false;
  bool _conflict = false;
  SrsReview? _pendingReview;
  Future<SrsOverview>? _summary;
  final _ratings = <SrsRating, int>{};

  @override
  void initState() {
    super.initState();
    if (widget.items.isEmpty) _summary = widget.repository.getOverview();
  }

  Future<void> _rate(SrsRating rating) async {
    if (!_answerVisible ||
        _saving ||
        _conflict ||
        _index >= widget.items.length) {
      return;
    }
    _pendingReview ??= SrsReview.forCard(widget.items[_index].card, rating);
    final review = _pendingReview!;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.repository.review(review);
      if (!mounted) return;
      setState(() {
        _ratings.update(review.rating, (count) => count + 1, ifAbsent: () => 1);
        _index++;
        _answerVisible = false;
        _pendingReview = null;
        if (_index == widget.items.length) {
          _summary = widget.repository.getOverview();
        }
      });
    } on SrsReviewConflict {
      if (mounted) setState(() => _conflict = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Повторение')),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: _index == widget.items.length
                    ? _buildSummary()
                    : _buildCard(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCard() {
    final item = widget.items[_index];
    final textTheme = Theme.of(context).textTheme;
    return [
      Text(
        '${item.card.target.type.label} ${_index + 1} из ${widget.items.length}${item.level == null ? '' : ' · HSK ${item.level}'}',
      ),
      LinearProgressIndicator(value: _index / widget.items.length),
      const SizedBox(height: 24),
      Text(
        item.character == null
            ? item.hanzi
            : '${item.pinyin}\n${item.translation}',
        locale: const Locale('zh', 'CN'),
        textAlign: TextAlign.center,
        style: textTheme.displayLarge,
      ),
      const SizedBox(height: 24),
      if (!_answerVisible) ...[
        Text(
          item.character == null
              ? 'Вспомните пиньинь и перевод, затем откройте ответ.'
              : 'Вспомните написание иероглифа и порядок черт, затем откройте ответ.',
          textAlign: TextAlign.center,
        ),
        FilledButton(
          onPressed: () => setState(() => _answerVisible = true),
          child: const Text('Показать ответ'),
        ),
      ] else ...[
        if (item.character != null) ...[
          Text(
            item.hanzi,
            textAlign: TextAlign.center,
            style: textTheme.displayLarge,
          ),
          OutlinedButton(
            onPressed: _saving || _pendingReview != null || _conflict
                ? null
                : () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => CharacterTrainerScreen(
                        initialCharacterId: item.character!.id,
                      ),
                    ),
                  ),
            child: const Text('Проверить написание'),
          ),
        ],
        Text(
          item.pinyin,
          textAlign: TextAlign.center,
          style: textTheme.titleLarge,
        ),
        Text(
          item.translation,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge,
        ),
        for (final example in item.examples)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(example.hanzi),
                  Text(example.pinyin),
                  Text(example.translation),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        const Text('Оцените, насколько легко вспомнили ответ.'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final rating in SrsRating.values)
              FilledButton.tonal(
                onPressed: _saving || _pendingReview != null || _conflict
                    ? null
                    : () => _rate(rating),
                child: Text(rating.label),
              ),
          ],
        ),
        if (_saving)
          const LinearProgressIndicator(semanticsLabel: 'Сохранение оценки'),
        if (_failed) ...[
          const Text('Не удалось сохранить оценку'),
          TextButton(
            onPressed: _saving ? null : () => _rate(_pendingReview!.rating),
            child: const Text('Повторить сохранение'),
          ),
        ],
        if (_conflict) ...[
          const Text('Расписание карточки изменилось. Обновите очередь.'),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('К очереди'),
          ),
        ],
      ],
    ];
  }

  List<Widget> _buildSummary() => [
    Text('Занятие завершено', style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 16),
    Text('Повторено карточек: $_index'),
    for (final rating in SrsRating.values)
      Text('${rating.label}: ${_ratings[rating] ?? 0}'),
    const SizedBox(height: 16),
    FutureBuilder<SrsOverview>(
      future: _summary,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Column(
            children: [
              const Text('Не удалось загрузить ближайшее повторение'),
              TextButton(
                onPressed: () {
                  setState(() {
                    _summary = widget.repository.getOverview();
                  });
                },
                child: const Text('Повторить'),
              ),
            ],
          );
        }
        if (!snapshot.hasData) return const LinearProgressIndicator();
        final overview = snapshot.data!;
        if (overview.dueCards.isNotEmpty) {
          return Text(
            'Сейчас есть ещё ${overview.dueCards.length} карточек для повторения',
          );
        }
        return Text(
          overview.nextReviewAt == null
              ? 'Запланированных повторений нет'
              : 'Ближайшее повторение: ${formatSrsDate(overview.nextReviewAt!)}',
        );
      },
    ),
    const SizedBox(height: 16),
    FilledButton(
      onPressed: _saving ? null : () => Navigator.of(context).pop(),
      child: const Text('К очереди'),
    ),
  ];
}

import 'bkrs_link.dart';
import '../srs/srs_target.dart';

import 'package:flutter/material.dart';

import 'word.dart';
import '../srs/add_to_review_button.dart';
import '../srs/srs_scope.dart';
import '../practice/audio_prompt.dart';
import '../characters/character_trainer_screen.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({
    super.key,
    required this.words,
    this.title = 'Словарь HSK 2.0',
    this.initialWordIndex = 0,
  });

  final List<Word> words;
  final String title;
  final int initialWordIndex;

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  int _wordIndex = 0;

  @override
  void initState() {
    super.initState();
    _wordIndex = widget.words.isEmpty
        ? 0
        : widget.initialWordIndex.clamp(0, widget.words.length - 1);
  }

  @override
  void didUpdateWidget(DictionaryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_wordIndex >= widget.words.length) {
      _wordIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: widget.words.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'В этой группе пока нет слов',
                      textAlign: TextAlign.center,
                    ),
                  )
                : _buildWord(context),
          ),
        ),
      ),
    );
  }

  Widget _buildWord(BuildContext context) {
    final theme = Theme.of(context);
    final word = widget.words[_wordIndex];
    final isLastWord = _wordIndex == widget.words.length - 1;

    return ListView(
      key: ValueKey(word.id),
      shrinkWrap: true,
      padding: const EdgeInsets.all(24),
      children: [
        Card(
          margin: EdgeInsets.zero,
          color: theme.colorScheme.surfaceContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: Column(
              children: [
                Text(
                  'HSK ${word.hskLevel} · Слово ${_wordIndex + 1} из ${widget.words.length}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Text(
                  word.hanzi,
                  locale: const Locale('zh', 'CN'),
                  style: theme.textTheme.displayMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  word.pinyin,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  word.translation,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        BkrsLink(word: word.hanzi),
        const SizedBox(height: 16),
        if (word.audioPath case final audio?)
          AudioPrompt(
            key: ValueKey(audio),
            asset: audio,
            playLabel: 'Произношение слова',
            onHeard: () {},
          ),
        AddToReviewButton(
          target: SrsTarget.word(word.id),
          repository: SrsScope.of(context),
        ),
        if (word.examples.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Написание иероглифов', style: theme.textTheme.titleMedium),
          Wrap(
            spacing: 8,
            children: [
              for (final rune
                  in word.hanzi.runes
                      .where((rune) => rune >= 0x4e00 && rune <= 0x9fff)
                      .toSet())
                ActionChip(
                  label: Text(String.fromCharCode(rune)),
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => CharacterTrainerScreen(
                        initialCharacterId: rune.toRadixString(16),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Примеры предложений', style: theme.textTheme.titleMedium),
          for (final example in word.examples)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _ExampleSentenceCard(example: example),
            ),
        ],
        if (widget.words.length > 1) ...[
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => setState(() {
              _wordIndex = isLastWord ? 0 : _wordIndex + 1;
            }),
            child: Text(isLastWord ? 'К первому слову' : 'Следующее слово'),
          ),
        ],
        if (_wordIndex > 0)
          TextButton(
            onPressed: () => setState(() => _wordIndex--),
            child: const Text('Предыдущее слово'),
          ),
      ],
    );
  }
}

class _ExampleSentenceCard extends StatelessWidget {
  const _ExampleSentenceCard({required this.example});

  final ExampleSentence example;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              example.hanzi,
              locale: const Locale('zh', 'CN'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              example.pinyin,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(example.translation, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

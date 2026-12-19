import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'character_painter.dart';
import 'character_repository.dart';
import 'handwriting_board.dart';
import 'study_character.dart';
import 'handwriting_repository.dart';
import 'ink_stroke.dart';
import '../srs/add_to_review_button.dart';
import '../srs/srs_scope.dart';
import '../srs/srs_target.dart';
import '../storage/study_storage_scope.dart';
import '../content/content_scope.dart';

class CharacterTrainerScreen extends StatefulWidget {
  const CharacterTrainerScreen({
    super.key,
    this.handwritingRepository,
    this.initialCharacterId,
    this.onDrawingSaved,
  });

  final HandwritingRepository? handwritingRepository;
  final String? initialCharacterId;
  final VoidCallback? onDrawingSaved;

  @override
  State<CharacterTrainerScreen> createState() => _CharacterTrainerScreenState();
}

class _CharacterTrainerScreenState extends State<CharacterTrainerScreen> {
  final _repository = CharacterRepository();
  late final HandwritingRepository _handwriting;
  bool _initialized = false;
  late List<StudyCharacter> _characters;
  final _drafts = <String, List<InkStroke>>{};
  int _selected = 0;
  late Future<CharacterStrokes> _strokes;

  Future<CharacterStrokes> _load(StudyCharacter character) async {
    if (character.strokesPath case final path?) {
      await ContentScope.read(context)?.verifyFiles([path]);
    }
    final strokes = await _repository.load(character);
    if (!_drafts.containsKey(character.id)) {
      final ink = await _handwriting.load(character.id);
      _drafts.putIfAbsent(character.id, () => ink);
    }
    return strokes;
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _characters =
        ContentScope.maybeOf(context)?.catalog?.characters ?? studyCharacters;
    if (_characters.isEmpty) _characters = studyCharacters;
    final initial = _characters.indexWhere(
      (character) => character.id == widget.initialCharacterId,
    );
    if (initial >= 0) _selected = initial;
    _handwriting =
        widget.handwritingRepository ??
        LocalHandwritingRepository(
          directory: StudyStorageScope.maybeOf(context)?.directory,
        );
    _strokes = _load(_characters[_selected]);
  }

  @override
  Widget build(BuildContext context) {
    final character = _characters[_selected];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Иероглифы'),
        actions: [
          IconButton(
            tooltip: 'Источники данных',
            icon: const Icon(Icons.info_outline),
            onPressed: () async {
              try {
                final license = await rootBundle.loadString(
                  'assets/characters/ARPHICPL.TXT',
                );
                if (!context.mounted) return;
                await showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Источники и лицензия'),
                    content: SingleChildScrollView(
                      child: SelectableText(
                        'Hanzi Writer Data / Make Me a Hanzi\nhttps://github.com/chanind/hanzi-writer-data\n\n$license',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Закрыть'),
                      ),
                    ],
                  ),
                );
              } catch (_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Не удалось загрузить лицензию'),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (var index = 0; index < _characters.length; index++)
                      ChoiceChip(
                        label: Text(_characters[index].hanzi),
                        selected: index == _selected,
                        onSelected: (_) => setState(() {
                          _selected = index;
                          _strokes = _load(_characters[index]);
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${character.hanzi} · ${character.pinyin} · ${character.translation}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                AddToReviewButton(
                  key: ValueKey(character.id),
                  target: SrsTarget.character(character.id),
                  repository: SrsScope.of(context),
                ),
                FutureBuilder<CharacterStrokes>(
                  key: ValueKey(character.id),
                  future: _strokes,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Column(
                        children: [
                          const Text(
                            'Не удалось загрузить иероглиф или сохранённый рисунок',
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _strokes = _load(character)),
                            child: const Text('Повторить загрузку'),
                          ),
                        ],
                      );
                    }
                    return _CharacterPractice(
                      key: ValueKey(character.id),
                      strokes: snapshot.data!,
                      ink: _drafts[character.id]!,
                      onSave: (ink) async {
                        await _handwriting.save(character.id, ink);
                        if (ink.isNotEmpty) widget.onDrawingSaved?.call();
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Данные черт: Hanzi Writer Data / Make Me a Hanzi. © Arphic Technology. ARPHIC Public License.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CharacterPractice extends StatefulWidget {
  const _CharacterPractice({
    super.key,
    required this.strokes,
    required this.ink,
    required this.onSave,
  });

  final CharacterStrokes strokes;
  final List<InkStroke> ink;
  final Future<void> Function(List<InkStroke>) onSave;

  @override
  State<_CharacterPractice> createState() => _CharacterPracticeState();
}

class _CharacterPracticeState extends State<_CharacterPractice>
    with SingleTickerProviderStateMixin {
  double _speed = 1;
  late final _animation = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.strokes.medians.length * 1100),
    value: 1,
  );

  void _step(int direction) {
    final count = widget.strokes.medians.length;
    _animation.stop();
    final position = _animation.value * count;
    final next = direction > 0 ? position.floor() + 1 : position.ceil() - 1;
    setState(() => _animation.value = next.clamp(0, count) / count);
  }

  void _setSpeed(double speed) {
    final running = _animation.isAnimating;
    _animation.stop();
    setState(() {
      _speed = speed;
      _animation.duration = Duration(
        milliseconds: (widget.strokes.medians.length * 1100 / speed).round(),
      );
    });
    if (running) _animation.forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SizedBox.square(
            dimension: 200,
            child: CustomPaint(
              painter: CharacterAnimationPainter(
                strokes: widget.strokes,
                animation: _animation,
                color: colors.primary,
                guideColor: colors.outlineVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _animation,
          builder: (context, _) {
            final count = widget.strokes.medians.length;
            return Column(
              children: [
                Text(
                  'Показано черт: ${(_animation.value * count).ceil().clamp(0, count)} из $count',
                ),
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _animation.forward(from: 0),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Порядок черт'),
                    ),
                    TextButton(
                      onPressed: _animation.isAnimating
                          ? () => setState(() => _animation.stop())
                          : () => _animation.forward(
                              from: _animation.value == 1
                                  ? 0
                                  : _animation.value,
                            ),
                      child: Text(
                        _animation.isAnimating ? 'Пауза' : 'Продолжить',
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Предыдущая черта',
                      onPressed: _animation.value <= 0 ? null : () => _step(-1),
                      icon: const Icon(Icons.skip_previous),
                    ),
                    TextButton(
                      onPressed: () {
                        _animation.stop();
                        setState(() => _animation.value = 0);
                      },
                      child: const Text('Сначала'),
                    ),
                    IconButton(
                      tooltip: 'Следующая черта',
                      onPressed: _animation.value >= 1 ? null : () => _step(1),
                      icon: const Icon(Icons.skip_next),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final speed in [.5, 1.0, 1.5])
                      ChoiceChip(
                        label: Text('$speed×'),
                        selected: _speed == speed,
                        onSelected: (_) => _setSpeed(speed),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Text(
          'Практика написания',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        HandwritingBoard(
          strokes: widget.strokes,
          ink: widget.ink,
          onSave: widget.onSave,
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import 'srs_card.dart';
import 'srs_date_format.dart';
import 'srs_repository.dart';

class AddToReviewButton extends StatefulWidget {
  const AddToReviewButton({
    super.key,
    required this.wordId,
    required this.repository,
  });

  final String wordId;
  final SrsRepository repository;

  @override
  State<AddToReviewButton> createState() => _AddToReviewButtonState();
}

class _AddToReviewButtonState extends State<AddToReviewButton> {
  late Stream<SrsCard?> _card;
  bool _adding = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _card = widget.repository.watchCard(widget.wordId);
  }

  @override
  void didUpdateWidget(AddToReviewButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.wordId != widget.wordId ||
        oldWidget.repository != widget.repository) {
      _card = widget.repository.watchCard(widget.wordId);
      _adding = false;
      _failed = false;
    }
  }

  Future<void> _add() async {
    if (_adding) return;
    final wordId = widget.wordId;
    setState(() {
      _adding = true;
      _failed = false;
    });
    try {
      await widget.repository.addWord(wordId);
    } catch (_) {
      if (mounted && widget.wordId == wordId) setState(() => _failed = true);
    } finally {
      if (mounted && widget.wordId == wordId) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SrsCard?>(
      key: ValueKey(widget.wordId),
      stream: _card,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Column(
            children: [
              const Text('Не удалось проверить расписание повторения'),
              TextButton(
                onPressed: () {
                  setState(() {
                    _card = widget.repository.watchCard(widget.wordId);
                  });
                },
                child: const Text('Повторить'),
              ),
            ],
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Text('Загрузка расписания…');
        }
        final card = snapshot.data;
        if (card != null) {
          return Column(
            children: [
              const OutlinedButton(
                onPressed: null,
                child: Text('В повторении'),
              ),
              Text('Следующее повторение: ${formatSrsDate(card.dueAt)}'),
            ],
          );
        }
        return Column(
          children: [
            FilledButton.tonalIcon(
              onPressed: _adding ? null : _add,
              icon: const Icon(Icons.repeat),
              label: Text(_adding ? 'Добавление…' : 'В повторение'),
            ),
            if (_failed)
              const Text('Не удалось добавить слово. Попробуйте ещё раз.'),
          ],
        );
      },
    );
  }
}

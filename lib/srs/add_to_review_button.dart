import 'package:flutter/material.dart';

import 'srs_card.dart';
import 'srs_date_format.dart';
import 'srs_repository.dart';
import 'srs_target.dart';

class AddToReviewButton extends StatefulWidget {
  const AddToReviewButton({
    super.key,
    required this.target,
    required this.repository,
  });

  final SrsTarget target;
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
    _card = widget.repository.watchCard(widget.target);
  }

  @override
  void didUpdateWidget(AddToReviewButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target ||
        oldWidget.repository != widget.repository) {
      _card = widget.repository.watchCard(widget.target);
      _adding = false;
      _failed = false;
    }
  }

  Future<void> _add() async {
    if (_adding) return;
    final target = widget.target;
    setState(() {
      _adding = true;
      _failed = false;
    });
    try {
      if (target.type == SrsItemType.word) {
        await widget.repository.addWord(target.itemId);
      } else {
        await widget.repository.addCharacter(target.itemId);
      }
    } catch (_) {
      if (mounted && widget.target == target) setState(() => _failed = true);
    } finally {
      if (mounted && widget.target == target) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SrsCard?>(
      key: ValueKey(widget.target),
      stream: _card,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Column(
            children: [
              const Text('Не удалось проверить расписание повторения'),
              TextButton(
                onPressed: () {
                  setState(() {
                    _card = widget.repository.watchCard(widget.target);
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
              const Text('Не удалось добавить материал. Попробуйте ещё раз.'),
          ],
        );
      },
    );
  }
}

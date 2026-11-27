import 'package:flutter/material.dart';

import 'character_painter.dart';
import 'study_character.dart';
import 'ink_stroke.dart';

class HandwritingBoard extends StatefulWidget {
  const HandwritingBoard({
    super.key,
    required this.strokes,
    required this.ink,
    required this.onSave,
  });

  final CharacterStrokes strokes;
  final List<InkStroke> ink;
  final Future<void> Function(List<InkStroke>) onSave;

  @override
  State<HandwritingBoard> createState() => _HandwritingBoardState();
}

class _HandwritingBoardState extends State<HandwritingBoard> {
  List<InkStroke> get _ink => widget.ink;
  bool _showTemplate = true;
  bool _compare = false;
  bool _drawing = false;
  bool _zoom = false;
  int _cell = 0;
  bool _saving = false;
  bool _saved = false;
  bool _saveFailed = false;

  void _changed() {
    _saved = false;
    _saveFailed = false;
  }

  Future<void> _save() async {
    if (_saving || _drawing) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.onSave(_ink);
      if (mounted) setState(() => _saved = true);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Offset _normalize(Offset position, double side, int cell) {
    final cellSide = _zoom ? side : side / 3;
    final origin = _zoom
        ? Offset.zero
        : Offset(cell % 3 * cellSide, cell ~/ 3 * cellSide);
    return Offset(
      ((position.dx - origin.dx) / cellSide).clamp(0.0, 1.0),
      ((position.dy - origin.dy) / cellSide).clamp(0.0, 1.0),
    );
  }

  void _start(Offset position, double side) {
    if (_drawing || _saving) return;
    final column = (position.dx / (side / 3)).floor().clamp(0, 2);
    final row = (position.dy / (side / 3)).floor().clamp(0, 2);
    setState(() {
      _changed();
      if (!_zoom) _cell = row * 3 + column;
      _ink.add(InkStroke(_cell, [_normalize(position, side, _cell)]));
      _drawing = true;
    });
  }

  void _move(Offset position, double side) {
    if (!_drawing || _ink.last.points.length >= 2000) return;
    final point = _normalize(position, side, _cell);
    if ((point - _ink.last.points.last).distance < .003) return;
    setState(() => _ink.last.points.add(point));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Обводка'),
                selected: _showTemplate,
                onSelected: (_) => setState(() {
                  _showTemplate = true;
                  _compare = false;
                }),
              ),
              ChoiceChip(
                label: const Text('По памяти'),
                selected: !_showTemplate,
                onSelected: (_) => setState(() {
                  _showTemplate = false;
                  _compare = false;
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Пишите пальцем. Для крупного поля выберите одну ячейку. Нажмите «Сохранить рисунок», чтобы вернуться к нему позже.',
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Одна ячейка крупно'),
            value: _zoom,
            onChanged: (value) => setState(() => _zoom = value),
          ),
          if (_zoom)
            Wrap(
              spacing: 4,
              children: [
                for (var index = 0; index < 9; index++)
                  ChoiceChip(
                    label: Text('${index + 1}'),
                    selected: _cell == index,
                    onSelected: (_) => setState(() => _cell = index),
                  ),
              ],
            ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final side = constraints.maxWidth;
              return Semantics(
                label: _zoom
                    ? 'Поле для рисования, ячейка ${_cell + 1}'
                    : 'Поле для рисования из девяти ячеек',
                child: AbsorbPointer(
                  absorbing: _saving,
                  child: GestureDetector(
                    key: const ValueKey('handwriting-canvas'),
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (details) =>
                        _start(details.localPosition, side),
                    onPanUpdate: (details) =>
                        _move(details.localPosition, side),
                    onPanEnd: (_) => setState(() => _drawing = false),
                    onPanCancel: () {
                      if (_drawing) {
                        setState(() {
                          _ink.removeLast();
                          _drawing = false;
                        });
                      }
                    },
                    onTapUp: (details) {
                      _start(details.localPosition, side);
                      setState(() => _drawing = false);
                    },
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: Size.square(side),
                        painter: _HandwritingPainter(
                          strokes: widget.strokes,
                          ink: _ink,
                          showTemplate: _showTemplate || _compare,
                          zoom: _zoom,
                          cell: _cell,
                          inkColor: colors.onSurface,
                          templateColor: colors.primary.withValues(
                            alpha: _compare ? .45 : .18,
                          ),
                          guideColor: colors.outlineVariant,
                          backgroundColor: colors.surfaceContainerLowest,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _ink.isEmpty || _drawing || _saving
                    ? null
                    : () => setState(() {
                        _ink.removeLast();
                        _changed();
                      }),
                icon: const Icon(Icons.undo),
                label: const Text('Отменить черту'),
              ),
              TextButton(
                onPressed: _ink.isEmpty || _drawing || _saving
                    ? null
                    : () => setState(() {
                        _ink.clear();
                        _changed();
                      }),
                child: const Text('Очистить всё'),
              ),
              if (!_showTemplate)
                FilledButton.tonal(
                  onPressed: () => setState(() => _compare = !_compare),
                  child: Text(
                    _compare ? 'Скрыть образец' : 'Сравнить с образцом',
                  ),
                ),
            ],
          ),
          if (_compare)
            const Text(
              'Сравните форму, пропорции и расположение черт. Оценка написания выполняется самостоятельно.',
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _saving || _drawing ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: Text(
              _saveFailed ? 'Повторить сохранение' : 'Сохранить рисунок',
            ),
          ),
          if (_saving)
            const LinearProgressIndicator(semanticsLabel: 'Сохранение рисунка'),
          if (_saved) const Text('Рисунок сохранён на устройстве'),
          if (_saveFailed)
            const Text('Не удалось сохранить рисунок. Повторите попытку.'),
        ],
      ),
    );
  }
}

class _HandwritingPainter extends CustomPainter {
  _HandwritingPainter({
    required this.strokes,
    required this.ink,
    required this.showTemplate,
    required this.zoom,
    required this.cell,
    required this.inkColor,
    required this.templateColor,
    required this.guideColor,
    required this.backgroundColor,
  });

  final CharacterStrokes strokes;
  final List<InkStroke> ink;
  final bool showTemplate;
  final bool zoom;
  final int cell;
  final Color inkColor;
  final Color templateColor;
  final Color guideColor;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = backgroundColor);
    final side = zoom ? size.width : size.width / 3;
    for (var index = 0; index < (zoom ? 1 : 9); index++) {
      final bounds = Rect.fromLTWH(
        index % 3 * side,
        index ~/ 3 * side,
        side,
        side,
      );
      paintWritingGuides(canvas, bounds, guideColor);
      canvas.save();
      canvas.clipRect(bounds.deflate(1));
      if (showTemplate) paintCharacter(canvas, bounds, strokes, templateColor);
      final paint = Paint()
        ..color = inkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * .028
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final stroke in ink.where(
        (stroke) => stroke.cell == (zoom ? cell : index),
      )) {
        final points = stroke.points
            .map((point) => bounds.topLeft + point * side)
            .toList(growable: false);
        if (points.length == 1) {
          canvas.drawCircle(
            points.first,
            paint.strokeWidth / 2,
            Paint()..color = inkColor,
          );
        } else {
          canvas.drawPath(Path()..addPolygon(points, false), paint);
        }
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_HandwritingPainter oldDelegate) => true;
}

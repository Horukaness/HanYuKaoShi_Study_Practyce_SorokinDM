import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'study_character.dart';

void paintCharacter(
  Canvas canvas,
  Rect bounds,
  CharacterStrokes strokes,
  Color color, {
  double? progress,
}) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = bounds.width * .045
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  for (var index = 0; index < strokes.medians.length; index++) {
    final points = strokes.medians[index];
    final path = Path();
    for (var pointIndex = 0; pointIndex < points.length; pointIndex++) {
      final point = Offset(
        bounds.left + points[pointIndex].dx * bounds.width,
        bounds.top + points[pointIndex].dy * bounds.height,
      );
      if (pointIndex == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    final fraction = progress == null
        ? 1.0
        : (progress - index).clamp(0.0, 1.0);
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * fraction), paint);
    }
  }
}

void paintWritingGuides(Canvas canvas, Rect bounds, Color color) {
  final paint = Paint()
    ..color = color
    ..strokeWidth = 1;
  canvas.drawRect(bounds.deflate(.5), paint..style = PaintingStyle.stroke);
  final lines = [
    (
      Offset(bounds.center.dx, bounds.top),
      Offset(bounds.center.dx, bounds.bottom),
    ),
    (
      Offset(bounds.left, bounds.center.dy),
      Offset(bounds.right, bounds.center.dy),
    ),
    (bounds.topLeft, bounds.bottomRight),
    (bounds.topRight, bounds.bottomLeft),
  ];
  for (final (start, end) in lines) {
    final delta = end - start;
    final length = delta.distance;
    for (var position = 0.0; position < length; position += 10) {
      canvas.drawLine(
        start + delta * (position / length),
        start + delta * (math.min(position + 4, length) / length),
        paint,
      );
    }
  }
}

class CharacterAnimationPainter extends CustomPainter {
  CharacterAnimationPainter({
    required this.strokes,
    required this.animation,
    required this.color,
    required this.guideColor,
  }) : super(repaint: animation);

  final CharacterStrokes strokes;
  final Animation<double> animation;
  final Color color;
  final Color guideColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    paintWritingGuides(canvas, bounds, guideColor);
    paintCharacter(canvas, bounds, strokes, color.withValues(alpha: .12));
    paintCharacter(
      canvas,
      bounds,
      strokes,
      color,
      progress: animation.value * strokes.medians.length,
    );
  }

  @override
  bool shouldRepaint(CharacterAnimationPainter oldDelegate) =>
      oldDelegate.strokes != strokes ||
      oldDelegate.color != color ||
      oldDelegate.guideColor != guideColor ||
      oldDelegate.animation != animation;
}

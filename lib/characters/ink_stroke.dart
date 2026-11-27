import 'dart:ui';

class InkStroke {
  InkStroke(this.cell, this.points);

  final int cell;
  final List<Offset> points;

  factory InkStroke.fromJson(Map<String, dynamic> json) {
    final cell = json['cell'];
    if (cell is! int || cell < 0 || cell > 8) {
      throw const FormatException('Неверный номер ячейки');
    }
    final values = json['points'];
    if (values is! List || values.isEmpty || values.length > 2000) {
      throw const FormatException('Неверные точки черты');
    }
    final points = values.map((value) {
      if (value is! List || value.length != 2) {
        throw const FormatException('Неверные координаты черты');
      }
      final x = value[0];
      final y = value[1];
      if (x is! num ||
          y is! num ||
          !x.isFinite ||
          !y.isFinite ||
          x < 0 ||
          x > 1 ||
          y < 0 ||
          y > 1) {
        throw const FormatException('Координаты за пределами ячейки');
      }
      return Offset(x.toDouble(), y.toDouble());
    }).toList();
    return InkStroke(cell, points);
  }

  Map<String, dynamic> toJson() => {
    'cell': cell,
    'points': points.map((point) => [point.dx, point.dy]).toList(),
  };
}

import 'dart:ui';

import '../dictionary/word.dart';

class StudyCharacter {
  const StudyCharacter({
    required this.id,
    required this.hanzi,
    required this.pinyin,
    required this.translation,
    this.strokesPath,
    this.audioPath,
    this.hskLevel = 1,
    this.examples = const [],
  });

  final String id;
  final String hanzi;
  final String pinyin;
  final String translation;
  final String? strokesPath;
  final String? audioPath;
  final int hskLevel;
  final List<ExampleSentence> examples;
}

const studyCharacters = [
  StudyCharacter(id: '4e00', hanzi: '一', pinyin: 'yī', translation: 'один'),
  StudyCharacter(id: '4e8c', hanzi: '二', pinyin: 'èr', translation: 'два'),
  StudyCharacter(id: '4e09', hanzi: '三', pinyin: 'sān', translation: 'три'),
  StudyCharacter(id: '4eba', hanzi: '人', pinyin: 'rén', translation: 'человек'),
  StudyCharacter(id: '5927', hanzi: '大', pinyin: 'dà', translation: 'большой'),
  StudyCharacter(
    id: '5c0f',
    hanzi: '小',
    pinyin: 'xiǎo',
    translation: 'маленький',
  ),
];

class CharacterStrokes {
  CharacterStrokes(this.medians);

  final List<List<Offset>> medians;

  factory CharacterStrokes.fromJson(Map<String, dynamic> json) {
    final medians = (json['medians'] as List)
        .map((stroke) {
          final points = (stroke as List)
              .map((point) {
                final pair = point as List;
                if (pair.length != 2) {
                  throw const FormatException('Неверные координаты черты');
                }
                return Offset(
                  (pair[0] as num) / 1024,
                  (900 - (pair[1] as num)) / 1024,
                );
              })
              .toList(growable: false);
          if (points.length < 2) {
            throw const FormatException('Недостаточно точек черты');
          }
          return points;
        })
        .toList(growable: false);
    if (medians.isEmpty) throw const FormatException('Нет данных черт');
    return CharacterStrokes(medians);
  }
}

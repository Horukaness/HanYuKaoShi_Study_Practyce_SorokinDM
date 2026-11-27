import 'dart:convert';

import 'package:flutter/services.dart';

import 'study_character.dart';

class CharacterRepository {
  CharacterRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final _cache = <String, CharacterStrokes>{};

  Future<CharacterStrokes> load(StudyCharacter character) async {
    if (_cache[character.id] case final cached?) return cached;
    final json = jsonDecode(
      await _bundle.loadString(
        'assets/characters/${character.id}.json',
        cache: false,
      ),
    );
    final strokes = CharacterStrokes.fromJson(json as Map<String, dynamic>);
    _cache[character.id] = strokes;
    return strokes;
  }
}

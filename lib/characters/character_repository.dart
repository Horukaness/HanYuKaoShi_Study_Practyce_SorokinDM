import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'study_character.dart';

class CharacterRepository {
  CharacterRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final _cache = <String, CharacterStrokes>{};

  Future<CharacterStrokes> load(StudyCharacter character) async {
    final key = character.strokesPath ?? character.id;
    if (_cache[key] case final cached?) return cached;
    final json = jsonDecode(
      character.strokesPath != null
          ? await File.fromUri(Uri.parse(character.strokesPath!)).readAsString()
          : await _bundle.loadString(
              'assets/characters/${character.id}.json',
              cache: false,
            ),
    );
    final strokes = CharacterStrokes.fromJson(json as Map<String, dynamic>);
    _cache[key] = strokes;
    return strokes;
  }
}

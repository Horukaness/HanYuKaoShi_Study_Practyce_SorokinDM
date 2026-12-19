import 'package:flutter/services.dart';

import 'dart:io';

import 'exam_paper.dart';

class ExamMaterials {
  const ExamMaterials();

  Future<void> verify(
    ExamPaper paper, {
    AssetBundle? bundle,
    Future<void> Function(Iterable<String>)? verifyFiles,
  }) async {
    paper.validate();
    await verifyFiles?.call(paper.assets);
    final audio = paper.questions
        .map((q) => q.audio)
        .whereType<String>()
        .toSet();
    for (final path in paper.assets) {
      final bytes = Uri.tryParse(path)?.scheme == 'file'
          ? ByteData.sublistView(
              await File.fromUri(Uri.parse(path)).readAsBytes(),
            )
          : await (bundle ?? rootBundle).load(path);
      if (bytes.lengthInBytes == 0) {
        throw FormatException('Пустой медиафайл: $path');
      }
      final data = bytes.buffer.asUint8List(
        bytes.offsetInBytes,
        bytes.lengthInBytes,
      );
      bool starts(List<int> prefix) =>
          data.length >= prefix.length &&
          List.generate(
            prefix.length,
            (i) => data[i] == prefix[i],
          ).every((match) => match);
      if (audio.contains(path)) {
        final mp3 =
            starts([73, 68, 51]) ||
            (data.length > 2 && data[0] == 255 && (data[1] & 224) == 224);
        final ogg = starts([79, 103, 103, 83]);
        final wav =
            starts([82, 73, 70, 70]) &&
            data.length > 12 &&
            data[8] == 87 &&
            data[9] == 65 &&
            data[10] == 86 &&
            data[11] == 69;
        if (!mp3 && !ogg && !wav) {
          throw FormatException('Повреждена аудиозапись: $path');
        }
      } else if (!starts([137, 80, 78, 71, 13, 10, 26, 10]) &&
          !starts([255, 216, 255])) {
        throw FormatException('Повреждено изображение: $path');
      }
    }
  }
}

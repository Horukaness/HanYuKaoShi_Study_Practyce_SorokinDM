enum ExamSection {
  listening('Аудирование'),
  reading('Чтение'),
  writing('Письмо');

  const ExamSection(this.label);
  final String label;
}

enum ExamMode { full, sectionPractice, listeningReading }

class ExamOption {
  const ExamOption({required this.text, this.image});
  final String text;
  final String? image;

  Map<String, dynamic> toJson() => {'text': text, 'image': image};
  factory ExamOption.fromJson(Map<String, dynamic> json) =>
      ExamOption(text: json['text'] as String, image: json['image'] as String?);
}

class ExamQuestion {
  ExamQuestion({
    required this.id,
    required this.section,
    required this.part,
    required this.instruction,
    required this.prompt,
    required List<ExamOption> options,
    required this.correctIndex,
    required this.explanation,
    this.image,
    this.audio,
    this.transcript,
  }) : options = List.unmodifiable(options);

  final String id;
  final ExamSection section;
  int gradeWriting(String value) {
    final answer = value
        .replaceAll(RegExp(r'\s+'), '')
        .replaceFirst(RegExp(r'[。.!！]$'), '');
    return answer == options[correctIndex].text
        ? correctIndex
        : (correctIndex == 0 ? 1 : 0);
  }

  final int part;
  final String instruction;
  final String prompt;
  final List<ExamOption> options;
  final int correctIndex;
  final String explanation;
  final String? image;
  final String? audio;
  final String? transcript;

  Map<String, dynamic> toJson() => {
    'id': id,
    'section': section.name,
    'part': part,
    'instruction': instruction,
    'prompt': prompt,
    'options': options.map((o) => o.toJson()).toList(),
    'correctIndex': correctIndex,
    'explanation': explanation,
    'image': image,
    'audio': audio,
    'transcript': transcript,
  };

  factory ExamQuestion.fromJson(Map<String, dynamic> json) => ExamQuestion(
    id: json['id'] as String,
    section: ExamSection.values.byName(json['section'] as String),
    part: json['part'] as int,
    instruction: json['instruction'] as String,
    prompt: json['prompt'] as String,
    options: (json['options'] as List)
        .map((o) => ExamOption.fromJson(Map<String, dynamic>.from(o as Map)))
        .toList(),
    correctIndex: json['correctIndex'] as int,
    explanation: json['explanation'] as String,
    image: json['image'] as String?,
    audio: json['audio'] as String?,
    transcript: json['transcript'] as String?,
  );
}

class ExamPaper {
  ExamPaper({
    required this.id,
    required this.version,
    required this.title,
    required this.level,
    required this.duration,
    required List<ExamQuestion> questions,
    this.mode = ExamMode.full,
    this.practiceSection,
    this.sourceTestId,
  }) : questions = List.unmodifiable(questions);

  final String id;
  final String version;
  final String title;
  final int level;
  final Duration duration;
  final List<ExamQuestion> questions;
  final ExamMode mode;
  final ExamSection? practiceSection;
  final String? sourceTestId;
  bool get isSectionPractice => mode == ExamMode.sectionPractice;
  bool get isListeningReading => mode == ExamMode.listeningReading;

  Map<ExamSection, int> get requiredCounts {
    if (isListeningReading) {
      return switch (level) {
        3 => {ExamSection.listening: 40, ExamSection.reading: 30},
        4 => {ExamSection.listening: 45, ExamSection.reading: 40},
        _ => {},
      };
    }
    return switch (level) {
      1 => {ExamSection.listening: 20, ExamSection.reading: 20},
      2 => {ExamSection.listening: 35, ExamSection.reading: 25},
      3 => {
        ExamSection.listening: 40,
        ExamSection.reading: 30,
        ExamSection.writing: 10,
      },
      4 => {
        ExamSection.listening: 45,
        ExamSection.reading: 40,
        ExamSection.writing: 15,
      },
      _ => {},
    };
  }

  Map<ExamSection, int> get expectedCounts {
    if (!isSectionPractice) return requiredCounts;
    final section = practiceSection;
    return section == null ? {} : {section: sectionQuestions(section).length};
  }

  List<int> partSizes(ExamSection section) => switch ((level, section)) {
    (1, ExamSection.listening) ||
    (1, ExamSection.reading) => const [5, 5, 5, 5],
    (2, ExamSection.listening) => const [10, 10, 10, 5],
    (2, ExamSection.reading) => const [5, 5, 5, 10],
    (3, ExamSection.listening) => const [10, 10, 10, 10],
    (3, ExamSection.reading) => const [10, 10, 10],
    (3, ExamSection.writing) => const [5, 5],
    (4, ExamSection.listening) => const [10, 15, 20],
    (4, ExamSection.reading) => const [10, 10, 20],
    _ => const [],
  };

  int get requiredTotal =>
      requiredCounts.values.fold(0, (total, count) => total + count);

  ExamPaper sectionPractice(ExamSection section) {
    if (isSectionPractice ||
        level > 2 ||
        !requiredCounts.containsKey(section)) {
      throw ArgumentError.value(section, 'section');
    }
    return ExamPaper(
      id: '$id-${section.name}-practice',
      version: version,
      sourceTestId: sourceTestId ?? id,
      title: 'HSK $level · ${section.label}',
      level: level,
      duration: Duration(
        minutes: section == ExamSection.listening
            ? (level == 2 ? 25 : 15)
            : (level == 2 ? 22 : 17),
      ),
      questions: sectionQuestions(section).toList(),
      mode: ExamMode.sectionPractice,
      practiceSection: section,
    );
  }

  Iterable<ExamQuestion> sectionQuestions(ExamSection section) =>
      questions.where((q) => q.section == section);

  Set<String> get assets => {
    for (final q in questions) ...[
      if (q.image != null) q.image!,
      if (q.audio != null) q.audio!,
      for (final o in q.options)
        if (o.image != null) o.image!,
    ],
  };

  List<String> get errors {
    final problems = <String>[];
    if (id.isEmpty ||
        version.isEmpty ||
        title.isEmpty ||
        requiredCounts.isEmpty ||
        (isSectionPractice &&
            (!requiredCounts.containsKey(practiceSection) || level > 2)) ||
        (!isSectionPractice && practiceSection != null)) {
      problems.add('Не заполнено описание экзамена.');
    }
    final minutes = isSectionPractice
        ? (level == 2
              ? (practiceSection == ExamSection.listening ? 25 : 22)
              : (practiceSection == ExamSection.listening ? 15 : 17))
        : isListeningReading
        ? {3: 70, 4: 75}[level]
        : {1: 35, 2: 50, 3: 85, 4: 100}[level];
    if (duration != Duration(minutes: minutes ?? 0)) {
      problems.add('Неверная продолжительность экзамена.');
    }
    for (final entry in expectedCounts.entries) {
      final actual = sectionQuestions(entry.key).length;
      if (actual != entry.value) {
        problems.add(
          '${entry.key.label}: требуется ${entry.value}, найдено $actual.',
        );
      }
      if (isSectionPractice &&
          (actual == 0 || actual > (requiredCounts[entry.key] ?? 0))) {
        problems.add('Неверное количество заданий тренировки.');
      }
      final sizes = partSizes(entry.key);
      for (var index = 0; index < sizes.length; index++) {
        final part = index + 1;
        final count = sectionQuestions(entry.key)
            .where((q) => q.part == part)
            .length;
        if (isSectionPractice ? count > sizes[index] : count != sizes[index]) {
          problems.add(
            '${entry.key.label}, часть $part: требуется ${sizes[index]} заданий.',
          );
        }
      }
    }
    final ids = <String>{};
    for (final q in questions) {
      if (q.id.isEmpty ||
          !ids.add(q.id) ||
          !expectedCounts.containsKey(q.section) ||
          q.part < 1 ||
          (level <= 2 && q.part > 4) ||
          q.instruction.isEmpty ||
          q.options.length < 2 ||
          q.options.any((o) => o.text.isEmpty) ||
          q.options.map((o) => o.text).toSet().length != q.options.length ||
          q.correctIndex < 0 ||
          q.correctIndex >= q.options.length ||
          q.explanation.isEmpty) {
        problems.add('Неверное описание задания ${q.id}.');
      }
      if (level == 3 &&
          !isListeningReading &&
          q.section == ExamSection.listening &&
          q.part == 1 &&
          q.image == null &&
          !q.options.any((o) => o.image != null)) {
        problems.add('Нет изображения для задания ${q.id}.');
      }
      if (level == 2) {
        final pictureChoice =
            (q.section == ExamSection.listening && q.part == 2) ||
            (q.section == ExamSection.reading && q.part == 1);
        final judgement =
            (q.section == ExamSection.listening && q.part == 1) ||
            (q.section == ExamSection.reading && q.part == 3);
        if ((q.section == ExamSection.reading && q.prompt.isEmpty) ||
            (pictureChoice &&
                (q.options.length < 5 ||
                    q.options.any((option) => option.image == null))) ||
            (judgement && q.options.length != 2) ||
            (q.section == ExamSection.listening &&
                q.part == 1 &&
                q.image == null) ||
            (q.section == ExamSection.listening &&
                q.part >= 3 &&
                q.options.length != 3)) {
          problems.add('Неверный формат задания HSK 2: ${q.id}.');
        }
      }
      if (q.section == ExamSection.listening &&
          (q.audio == null || q.audio!.isEmpty)) {
        problems.add('У задания ${q.id} нет аудиозаписи.');
      }
    }
    for (final path in assets) {
      final uri = Uri.tryParse(path);
      final local =
          uri != null &&
          uri.scheme == 'file' &&
          uri.host.isEmpty &&
          uri.path.startsWith('/') &&
          !uri.hasQuery &&
          !uri.hasFragment;
      if ((!path.startsWith('assets/') && !local) ||
          path.contains('..') ||
          path.contains('\\')) {
        problems.add('Недопустимый путь к медиа.');
      }
    }
    return problems;
  }

  void validate() {
    if (errors.isNotEmpty) throw FormatException(errors.join('\n'));
  }

  Map<String, dynamic> toJson() => {
    'schema': 1,
    'scoring': 'equal-section-v1',
    'mode': mode.name,
    'practiceSection': practiceSection?.name,
    if (sourceTestId != null) 'sourceTestId': sourceTestId,
    'id': id,
    'version': version,
    'title': title,
    'level': level,
    'seconds': duration.inSeconds,
    'questions': questions.map((q) => q.toJson()).toList(),
  };

  factory ExamPaper.fromJson(Map<String, dynamic> json) {
    if (json['schema'] != 1 || json['scoring'] != 'equal-section-v1') {
      throw const FormatException('Неизвестный формат экзамена');
    }
    final paper = ExamPaper(
      id: json['id'] as String,
      sourceTestId: json['sourceTestId'] as String?,
      version: json['version'] as String,
      title: json['title'] as String,
      level: json['level'] as int,
      duration: Duration(seconds: json['seconds'] as int),
      questions: (json['questions'] as List)
          .map(
            (q) => ExamQuestion.fromJson(Map<String, dynamic>.from(q as Map)),
          )
          .toList(),
      mode: ExamMode.values.byName(json['mode'] as String? ?? 'full'),
      practiceSection: json['practiceSection'] == null
          ? null
          : ExamSection.values.byName(json['practiceSection'] as String),
    );
    paper.validate();
    return paper;
  }
}

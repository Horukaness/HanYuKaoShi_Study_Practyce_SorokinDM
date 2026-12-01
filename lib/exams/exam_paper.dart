enum ExamSection {
  listening('Аудирование'),
  reading('Чтение'),
  writing('Письмо');

  const ExamSection(this.label);
  final String label;
}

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
  }) : questions = List.unmodifiable(questions);

  final String id;
  final String version;
  final String title;
  final int level;
  final Duration duration;
  final List<ExamQuestion> questions;

  Map<ExamSection, int> get expectedCounts => switch (level) {
    1 => {ExamSection.listening: 20, ExamSection.reading: 20},
    2 => {ExamSection.listening: 35, ExamSection.reading: 25},
    3 => {
      ExamSection.listening: 40,
      ExamSection.reading: 30,
      ExamSection.writing: 10,
    },
    _ => {},
  };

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
        expectedCounts.isEmpty) {
      problems.add('Не заполнено описание экзамена.');
    }
    final minutes = {1: 35, 2: 50, 3: 85}[level];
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
      if (level == 1) {
        for (var part = 1; part <= 4; part++) {
          if (sectionQuestions(entry.key).where((q) => q.part == part).length !=
              5) {
            problems.add(
              '${entry.key.label}, часть $part: требуется 5 заданий.',
            );
          }
        }
      }
    }
    final ids = <String>{};
    for (final q in questions) {
      if (q.id.isEmpty ||
          !ids.add(q.id) ||
          !expectedCounts.containsKey(q.section) ||
          q.part < 1 ||
          (level == 1 && q.part > 4) ||
          q.instruction.isEmpty ||
          q.options.length < 2 ||
          q.options.any((o) => o.text.isEmpty) ||
          q.options.map((o) => o.text).toSet().length != q.options.length ||
          q.correctIndex < 0 ||
          q.correctIndex >= q.options.length ||
          q.explanation.isEmpty) {
        problems.add('Неверное описание задания ${q.id}.');
      }
      if (q.section == ExamSection.listening &&
          (q.audio == null || q.audio!.isEmpty)) {
        problems.add('У задания ${q.id} нет аудиозаписи.');
      }
    }
    for (final path in assets) {
      if (!path.startsWith('assets/') ||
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
      version: json['version'] as String,
      title: json['title'] as String,
      level: json['level'] as int,
      duration: Duration(seconds: json['seconds'] as int),
      questions: (json['questions'] as List)
          .map(
            (q) => ExamQuestion.fromJson(Map<String, dynamic>.from(q as Map)),
          )
          .toList(),
    );
    paper.validate();
    return paper;
  }
}

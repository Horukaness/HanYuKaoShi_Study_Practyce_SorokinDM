enum WordCategory {
  verb('Глаголы'),
  verbVerb('Глагольно-глагольные конструкции'),
  verbObject('Глагольно-объектные конструкции'),
  noun('Существительные'),
  adjective('Прилагательные'),
  adverb('Наречия'),
  pronoun('Местоимения'),
  numeral('Числительные'),
  measureWord('Счётные слова'),
  preposition('Предлоги'),
  conjunction('Союзы'),
  particle('Частицы'),
  other('Другие слова');

  const WordCategory(this.label);

  final String label;
}

class Word {
  const Word({
    required this.id,
    required this.hanzi,
    required this.pinyin,
    required this.translation,
    required this.hskLevel,
    required this.categories,
    required this.examples,
    this.audioPath,
  });

  final String id;
  final String hanzi;
  final String pinyin;
  final String translation;
  final int hskLevel;
  final Set<WordCategory> categories;
  final List<ExampleSentence> examples;
  final String? audioPath;
}

class ExampleSentence {
  const ExampleSentence({
    required this.hanzi,
    required this.pinyin,
    required this.translation,
  });

  final String hanzi;
  final String pinyin;
  final String translation;
}

String learningText(String value) => value
    .split('\n')
    .where((line) => !(line.contains('Tatoeba') && line.contains('CC BY')))
    .join('\n')
    .trim();

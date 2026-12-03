enum SrsItemType {
  word('Слово'),
  character('Иероглиф');

  const SrsItemType(this.label);
  final String label;
}

class SrsTarget {
  const SrsTarget(this.type, this.itemId);
  const SrsTarget.word(this.itemId) : type = SrsItemType.word;
  const SrsTarget.character(this.itemId) : type = SrsItemType.character;

  final SrsItemType type;
  final String itemId;
  String get key => '${type.name}:$itemId';

  @override
  bool operator ==(Object other) =>
      other is SrsTarget && type == other.type && itemId == other.itemId;

  @override
  int get hashCode => Object.hash(type, itemId);
}

class VocabWord {
  final String word;
  final String definition;
  final List<String> synonyms;
  final List<String> antonyms;
  final List<String> examples;

  VocabWord({
    required this.word,
    required this.definition,
    required this.synonyms,
    required this.antonyms,
    required this.examples,
  });

  factory VocabWord.fromJson(Map<String, dynamic> json) {
    return VocabWord(
      word: json['word'] ?? '',
      definition: json['definition'] ?? '',
      synonyms: List<String>.from(json['synonyms'] ?? []),
      antonyms: List<String>.from(json['antonyms'] ?? []),
      examples: List<String>.from(json['examples'] ?? []),
    );
  }
}

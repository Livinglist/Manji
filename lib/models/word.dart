import 'package:kanji_dictionary/resource/constants.dart';

enum WordType { noun, verb, adjective }

class Word {
  Word({
    required this.wordText,
    required this.wordFurigana,
    required this.meanings,
  });

  Word.fromString(String str)
    : wordText = str.split('^')[0],
      wordFurigana = str.split('^')[1],
      meanings = str.split('^')[2];

  Word.fromMap(Map<String, dynamic> map)
    : wordText = map[Keys.wordTextKey] as String,
      wordFurigana = map[Keys.wordFuriganaKey] as String,
      meanings = map[Keys.wordMeaningsKey] as String;

  String wordText;
  String wordFurigana;
  String meanings;

  Map<String, dynamic> toMap() => <String, dynamic>{
    Keys.wordTextKey: wordText,
    Keys.wordFuriganaKey: wordFurigana,
    Keys.wordMeaningsKey: meanings,
  };

  @override
  String toString() => '$wordText^$wordFurigana^$meanings';

  @override
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      other is Word && other.wordText == wordText && other.meanings == meanings;

  @override
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => wordText.hashCode + meanings.hashCode;
}

String wordTypeToString(WordType wordType) => wordType.name;

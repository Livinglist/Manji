import 'dart:convert';

import 'package:kanji_dictionary/resource/constants.dart';

class Token {
  Token({required this.text, this.furigana}) : containsKanji = furigana != null;

  Token.fromMap(Map<String, dynamic> map)
    : text = map[Keys.textKey] as String,
      furigana = map[Keys.furiganaKey] as String?,
      containsKanji = map[Keys.furiganaKey] != null;

  String text;
  String? furigana;
  bool containsKanji;

  Map<String, dynamic> toMap() => <String, dynamic>{
    Keys.textKey: text,
    Keys.furiganaKey: furigana,
  };
}

class Sentence {
  Sentence({
    required this.tokens,
    required this.text,
    required this.englishText,
    this.id,
    this.kanji,
  });

  Sentence.fromMap(Map<String, dynamic> map)
    : text = map[Keys.textKey] as String,
      englishText = map[Keys.englishTextKey] as String,
      tokens = (map[Keys.tokensKey] as List<dynamic>)
          .map(
            (dynamic token) => Token.fromMap(
              token is String
                  ? jsonDecode(token) as Map<String, dynamic>
                  : token as Map<String, dynamic>,
            ),
          )
          .toList();

  Sentence.fromDBMap(Map<String, dynamic> map)
    : id = map[Keys.idKey] as int?,
      text = map[Keys.textKey] as String,
      englishText = map[Keys.englishTextKey] as String,
      tokens = (jsonDecode(map[Keys.tokensKey] as String) as List<dynamic>)
          .map(
            (dynamic token) => Token.fromMap(
              jsonDecode(token as String) as Map<String, dynamic>,
            ),
          )
          .toList();

  Sentence.fromJsonString(String str)
    : this.fromDBMap(jsonDecode(str) as Map<String, dynamic>);

  int? id;
  String? kanji;
  List<Token> tokens;
  String text;
  String englishText;

  Map<String, dynamic> toMap() => <String, dynamic>{
    Keys.textKey: text,
    Keys.englishTextKey: englishText,
    Keys.tokensKey: tokens
        .map((Token token) => jsonEncode(token.toMap()))
        .toList(),
  };

  Map<String, dynamic> toDBMap() => <String, dynamic>{
    Keys.idKey: id,
    Keys.textKey: text,
    Keys.englishTextKey: englishText,
    Keys.tokensKey: jsonEncode(
      tokens.map((Token token) => jsonEncode(token.toMap())).toList(),
    ),
  };

  String toJsonString() => jsonEncode(toMap());
}

String sentencesToJson(List<Sentence> sentences) => jsonEncode(
  sentences.map((Sentence sentence) => jsonEncode(sentence.toMap())).toList(),
);

Future<List<Sentence>> jsonToSentences(List<String> jsonStrs) async =>
    Future<List<Sentence>>(
      () => jsonStrs
          .map(
            (String sentence) =>
                Sentence.fromMap(jsonDecode(sentence) as Map<String, dynamic>),
          )
          .toList(),
    );

Future<List<Sentence>> jsonStringToSentences(String jsonStr) async =>
    jsonToSentences((jsonDecode(jsonStr) as List<dynamic>).cast<String>());

Stream<Sentence> jsonToSentencesStream(String jsonStr) async* {
  final List<String> sentences = (jsonDecode(jsonStr) as List<dynamic>)
      .cast<String>();
  for (final String sentence in sentences) {
    yield Sentence.fromMap(jsonDecode(sentence) as Map<String, dynamic>);
  }
}

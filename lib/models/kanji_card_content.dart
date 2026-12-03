import 'package:kanji_dictionary/models/kanji.dart';

export 'package:kanji_dictionary/models/kanji.dart';

enum ContentType { kanji, meaning, yomi }

class KanjiCardContent {
  KanjiCardContent({required this.kanji, required this.contentType});

  final Kanji kanji;
  final ContentType contentType;
  bool isMemorized = false;

  @override
  String toString() => '${kanji.kanji} $contentType';
}

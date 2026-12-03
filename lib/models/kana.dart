import 'package:flutter/services.dart';

abstract class Kana {
  Kana({required this.kana, required this.pron});

  Kana.fromMap(Map<String, dynamic> map)
    : kana = map['Kana'] as String,
      pron = map['Pron'] as String;

  String kana;
  String pron;
  ByteData? byteData;
}

class Hiragana extends Kana {
  Hiragana({required String hiragana, required super.pron})
    : super(kana: hiragana);

  Hiragana.fromMap(super.map) : super.fromMap();

  String get hiragana => kana;
}

class Katakana extends Kana {
  Katakana({required String katakana, required super.pron})
    : super(kana: katakana);

  Katakana.fromMap(super.map) : super.fromMap();

  String get katakana => kana;
}

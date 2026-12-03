import 'dart:collection';
import 'dart:convert';
import 'dart:math';

import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/resource/constants.dart';

enum QuestionType {
  kanjiToKatakana,
  kanjiToMeaning,
  kanjiToHiragana,
  meaningToKanji,
  yomikataToKanji,
}

class Question {
  Question({
    required this.targetedKanji,
    this.questionType = QuestionType.kanjiToKatakana,
    List<String>? mockChoices,
  }) : assert(
         questionType != QuestionType.kanjiToMeaning ||
             mockChoices?.length == 3,
         'Meaning questions need three choices.',
       ) {
    switch (questionType) {
      case QuestionType.kanjiToMeaning:
        generateKanjiToMeaningChoices(mockChoices!);
      case QuestionType.kanjiToHiragana:
        generateKanjiToHiraganaChoices(mockChoices!);
      case QuestionType.kanjiToKatakana:
      case QuestionType.meaningToKanji:
      case QuestionType.yomikataToKanji:
        generateKanjiToKatakanaChoices();
    }
  }

  Question.from(Question question)
    : targetedKanji = question.targetedKanji,
      questionType = question.questionType,
      _choices = question.choices,
      selected = question.selected,
      rightAnswer = question.rightAnswer;

  Question.fromMap(Map<String, dynamic> map)
    : id = map[Keys.idKey] as int?,
      targetedKanji = map[Keys.kanjiKey] as Kanji,
      _choices = (jsonDecode(map[Keys.choicesKey] as String) as List<dynamic>)
          .cast<String>(),
      rightAnswer = map[Keys.rightAnswerKey] as String,
      selected = map[Keys.selectedIndexKey] as int?,
      questionType =
          QuestionType.values[map[Keys.questionTypeKey] as int? ?? 0];

  int? id;
  final Kanji targetedKanji;
  late String rightAnswer;
  final List<String> wrongAnswers = <String>[];
  int? selected;
  late List<String> _choices;
  final QuestionType questionType;

  bool get isCorrect => selected != null && choices[selected!] == rightAnswer;
  List<String> get choices => _choices;

  void generateKanjiToKatakanaChoices() {
    String targetedKana;
    if (targetedKanji.onyomi.isNotEmpty) {
      final List<String> candidates =
          targetedKanji.onyomi
              .where((String kana) => !kana.contains(RegExp('[.-]')))
              .toList()
            ..shuffle(Random(DateTime.now().millisecondsSinceEpoch));
      targetedKana = candidates.first;
    } else {
      targetedKana = targetedKanji.kunyomi.first;
    }
    rightAnswer = targetedKana;
    final String firstKana = targetedKana[0];
    if (kanaShiftMap.containsKey(firstKana)) {
      final List<String> shiftableKanas = List<String>.from(
        kanaShiftMap[firstKana]!,
      )..remove(firstKana);
      final List<String> tempKanas = <String>[];
      int pos = -1;
      for (int i = 0; i < 3; i++) {
        while (pos == -1 || tempKanas.contains(shiftableKanas[pos])) {
          pos = Random(DateTime.now().millisecondsSinceEpoch)
              .nextInt(shiftableKanas.length);
        }
        tempKanas.add(shiftableKanas.elementAt(pos));
        wrongAnswers.add(
          rightAnswer.replaceFirst(firstKana, shiftableKanas.elementAt(pos)),
        );
      }
    }
    _choices = <String>[rightAnswer, ...wrongAnswers]..shuffle();
  }

  void generateKanjiToMeaningChoices(List<String> mockChoices) {
    rightAnswer = targetedKanji.meaning;
    wrongAnswers.addAll(mockChoices);
    _choices = <String>[rightAnswer, ...wrongAnswers]..shuffle();
  }

  void generateKanjiToHiraganaChoices(List<String> mockChoices) {
    final String targetedHiragana = targetedKanji.kunyomi.toString();
    rightAnswer = targetedHiragana.substring(1, targetedHiragana.length - 1);
    wrongAnswers.addAll(mockChoices);
    _choices = <String>[rightAnswer, ...wrongAnswers]..shuffle();
  }

  List<String> getShiftableKana(String kana) =>
      List<String>.from(kanaShiftMap[kana]!)..remove(kana);

  Map<String, dynamic> toMap() => <String, dynamic>{
    Keys.kanjiIdKey: targetedKanji.id,
    Keys.choicesKey: jsonEncode(_choices),
    Keys.rightAnswerKey: rightAnswer,
    Keys.selectedIndexKey: selected,
    Keys.questionTypeKey: questionType.index,
  };

  @override
  String toString() =>
      'kanji: $targetedKanji, choices: $_choices, selected: $selected';
}

const List<String> hiraganaA = <String>[
  'あ',
  'か',
  'が',
  'さ',
  'ざ',
  'た',
  'だ',
  'な',
  'は',
  'ぱ',
  'ば',
  'ま',
  'や',
  'ら',
  'わ',
];
const List<String> hiraganaI = <String>[
  'い',
  'き',
  'ぎ',
  'し',
  'じ',
  'ち',
  'に',
  'ひ',
  'び',
  'ぴ',
  'み',
  'り',
];
const List<String> hiraganaU = <String>[
  'う',
  'ぐ',
  'く',
  'す',
  'ず',
  'ぬ',
  'ふ',
  'ぶ',
  'ぷ',
  'む',
  'ゆ',
  'る',
  'つ',
];
const List<String> hiraganaE = <String>[
  'え',
  'け',
  'げ',
  'せ',
  'ぜ',
  'て',
  'で',
  'ね',
  'へ',
  'べ',
  'ぺ',
  'れ',
  'め',
];
const List<String> hiraganaO = <String>[
  'お',
  'こ',
  'ご',
  'そ',
  'ぞ',
  'と',
  'ど',
  'の',
  'ほ',
  'ぼ',
  'ぽ',
  'も',
  'よ',
  'ろ',
  'を',
];

const List<String> katakanaA = <String>[
  'ア',
  'カ',
  'ガ',
  'サ',
  'ザ',
  'タ',
  'ダ',
  'ナ',
  'ハ',
  'パ',
  'バ',
  'マ',
  'ヤ',
  'ラ',
  'ワ',
];
const List<String> katakanaI = <String>[
  'イ',
  'キ',
  'ギ',
  'シ',
  'ジ',
  'チ',
  'ニ',
  'ヒ',
  'ビ',
  'ピ',
  'ミ',
  'リ',
];
const List<String> katakanaU = <String>[
  'ウ',
  'グ',
  'ク',
  'ス',
  'ズ',
  'ヌ',
  'フ',
  'ブ',
  'プ',
  'ム',
  'ユ',
  'ル',
  'ツ',
];
const List<String> katakanaE = <String>[
  'エ',
  'ケ',
  'ゲ',
  'セ',
  'ゼ',
  'テ',
  'デ',
  'ネ',
  'ヘ',
  'ベ',
  'ペ',
  'レ',
  'メ',
];
const List<String> katakanaO = <String>[
  'オ',
  'コ',
  'ゴ',
  'ソ',
  'ゾ',
  'ト',
  'ド',
  'ノ',
  'ホ',
  'ボ',
  'ポ',
  'モ',
  'ヨ',
  'ロ',
  'ヲ',
];

final HashMap<String, List<String>> kanaShiftMap =
    HashMap<String, List<String>>.fromEntries(<MapEntry<String, List<String>>>[
      ...hiraganaA.map(
        (String kana) => MapEntry<String, List<String>>(kana, hiraganaA),
      ),
      ...hiraganaI.map(
        (String kana) => MapEntry<String, List<String>>(kana, hiraganaI),
      ),
      ...hiraganaU.map(
        (String kana) => MapEntry<String, List<String>>(kana, hiraganaU),
      ),
      ...hiraganaE.map(
        (String kana) => MapEntry<String, List<String>>(kana, hiraganaE),
      ),
      ...hiraganaO.map(
        (String kana) => MapEntry<String, List<String>>(kana, hiraganaO),
      ),
      ...katakanaA.map(
        (String kana) => MapEntry<String, List<String>>(kana, katakanaA),
      ),
      ...katakanaI.map(
        (String kana) => MapEntry<String, List<String>>(kana, katakanaI),
      ),
      ...katakanaU.map(
        (String kana) => MapEntry<String, List<String>>(kana, katakanaU),
      ),
      ...katakanaE.map(
        (String kana) => MapEntry<String, List<String>>(kana, katakanaE),
      ),
      ...katakanaO.map(
        (String kana) => MapEntry<String, List<String>>(kana, katakanaO),
      ),
    ]);

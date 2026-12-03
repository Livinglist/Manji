import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanji_dictionary/models/incorrect_question.dart';
import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/models/kanji_list.dart';
import 'package:kanji_dictionary/models/quiz.dart';
import 'package:kanji_dictionary/models/sentence.dart';
import 'package:kanji_dictionary/models/word.dart';
import 'package:kanji_dictionary/resource/constants.dart';

Kanji createKanji() => Kanji(
  id: 42,
  kanji: '一',
  onyomi: <String>['イチ'],
  kunyomi: <String>['ひと'],
  meaning: 'one',
  grade: 1,
  jlpt: 5,
  strokes: 1,
  frequency: 2,
  parts: <String>['一'],
  onyomiWords: <Word>[
    Word(wordText: '一月', wordFurigana: 'いちがつ', meanings: 'January'),
  ],
  kunyomiWords: <Word>[],
);

void main() {
  test('kanji database round trip preserves identity and study history', () {
    final Kanji kanji = createKanji()..timeStamps.add(123456);
    final Kanji restored = Kanji.fromDBMap(kanji.toDBMap());

    expect(restored.id, 42);
    expect(restored.kanji, kanji.kanji);
    expect(restored.timeStamps, <int>[123456]);
    expect(restored.onyomiWords.single, kanji.onyomiWords.single);
    expect(restored.radicals, isEmpty);
  });

  test(
    'sentences preserve tokens with optional furigana in stored formats',
    () {
      final Sentence sentence = Sentence(
        text: '一です。',
        englishText: 'It is one.',
        tokens: <Token>[
          Token(text: '一', furigana: 'いち'),
          Token(text: 'です。'),
        ],
      );
      final List<Sentence> restored = <Sentence>[
        Sentence.fromMap(sentence.toMap()),
        Sentence.fromDBMap(sentence.toDBMap()),
      ];

      for (final Sentence item in restored) {
        expect(item.text, sentence.text);
        expect(item.englishText, sentence.englishText);
        expect(item.tokens.first.furigana, 'いち');
        expect(item.tokens.first.containsKanji, isTrue);
        expect(item.tokens.last.furigana, isNull);
        expect(item.tokens.last.containsKanji, isFalse);
      }
    },
  );

  test('kanji lists read database strings and remote list values', () {
    final List<String> entries = <String>[
      '一',
      jsonEncode(createKanji().onyomiWords.single.toMap()),
      jsonEncode(<String, dynamic>{Keys.textKey: '一です。'}),
    ];
    final KanjiList list = KanjiList(name: 'Practice', kanjiStrs: entries);
    final List<KanjiList> restored = <KanjiList>[
      KanjiList.fromMap(list.toMap()),
      KanjiList.fromMap(<String, dynamic>{
        'uid': list.uid,
        'name': list.name,
        'kanjiStrs': entries,
      }),
      ...kanjiListsFromJsonStr(kanjiListsToJsonStr(<KanjiList>[list])),
    ];

    for (final KanjiList item in restored) {
      expect(item.uid, list.uid);
      expect(item.kanjiStrs, entries);
      expect(item.kanjiCount, 1);
      expect(item.wordCount, 1);
      expect(item.sentenceCount, 1);
    }
    expect(kanjiListsFromJsonStr(null), isEmpty);
  });

  test('copied and restored questions preserve the selected answer', () {
    final Kanji kanji = createKanji();
    final Question question = Question(
      targetedKanji: kanji,
      questionType: QuestionType.kanjiToMeaning,
      mockChoices: <String>['two', 'three', 'four'],
    );
    expect(question.selected, isNull);
    expect(question.isCorrect, isFalse);

    question.selected = question.choices.indexOf(question.rightAnswer);
    final Question copy = IncorrectQuestion.fromQuestion(question);
    final Question restored = Question.fromMap(<String, dynamic>{
      ...question.toMap(),
      Keys.kanjiKey: kanji,
    });
    expect(copy.isCorrect, isTrue);
    expect(restored.isCorrect, isTrue);
    expect(restored.selected, question.selected);
  });

  test('quiz creates and scores questions from its targeted kanji', () {
    final Quiz quiz = Quiz(targetedKanjis: <Kanji>[createKanji()]);
    expect(quiz.questionsCount, 1);
    expect(
      quiz.submitAnswer(
        quiz.currentQuestion.choices.indexOf(quiz.currentQuestion.rightAnswer),
      ),
      isFalse,
    );
    expect(quiz.getQuizResult().totalCorrect, 1);
    expect(quiz.getQuizResult().percentage, 100);
  });
}

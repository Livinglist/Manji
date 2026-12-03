import 'dart:math' show Random;

import 'package:flutter/foundation.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/models/quiz.dart';
import 'package:rxdart/rxdart.dart';

class QuizBloc {
  final BehaviorSubject<Quiz> _quizFetcher = BehaviorSubject<Quiz>();

  Stream<Quiz> get quiz => _quizFetcher.stream;

  void generateQuiz(List<Kanji> kanjis) {
    final Quiz quiz = generate(kanjis);
    if (_quizFetcher.isClosed == false) _quizFetcher.sink.add(quiz);
  }

  List<Kanji> generateQuizFromJLPT(int jlpt, {int amount = 0}) {
    List<Kanji> kanjis = KanjiBloc.instance.allKanjisList
        .where((Kanji kanji) => kanji.jlpt == jlpt)
        .toList();
    if (amount != 0 && amount < kanjis.length) {
      final int start = Random(DateTime.now().millisecondsSinceEpoch)
          .nextInt(kanjis.length - amount + 1);
      kanjis = kanjis.sublist(start, start + amount);
    }
    compute<List<Kanji>, Quiz>(generate, kanjis).then((Quiz quiz) {
      if (_quizFetcher.isClosed == false) _quizFetcher.sink.add(quiz);
    });
    return kanjis;
  }

  void dispose() {
    _quizFetcher.close();
  }
}

Quiz generate(List<Kanji> kanjis) {
  final List<Question> questions = <Question>[];

  kanjis.shuffle();

  if (kanjis.length < 4) {
    for (int i = 0; i < kanjis.length; i++) {
      questions.add(Question(targetedKanji: kanjis[i]));
    }
  } else {
    for (int i = 0; i < kanjis.length; i++) {
      //KanjiToKatakana
      questions.add(Question(targetedKanji: kanjis[i]));

      //KanjiToMeaning
      final Random random = Random(DateTime.now().millisecondsSinceEpoch + i);
      final Set<int> set = <int>{};
      while (set.length != 3) {
        final int index = random.nextInt(kanjis.length);
        if (index != i) set.add(index);
      }

      List<int> indexes = set.toList();
      String a = kanjis[indexes[0]].meaning;
      String b = kanjis[indexes[1]].meaning;
      String c = kanjis[indexes[2]].meaning;

      questions.add(
        Question(
          targetedKanji: kanjis[i],
          mockChoices: <String>[a, b, c],
          questionType: QuestionType.kanjiToMeaning,
        ),
      );

      //KanjiToHiragana
      set.clear();
      while (set.length != 3) {
        final int index = random.nextInt(kanjis.length);
        if (index != i) set.add(index);
      }
      indexes = set.toList();
      a = kanjis[indexes[0]].kunyomi.isEmpty
          ? '[すき]'
          : kanjis[indexes[0]].kunyomi.toString();
      a = a.substring(1, a.length - 1);
      b = kanjis[indexes[1]].kunyomi.isEmpty
          ? '[すき]'
          : kanjis[indexes[1]].kunyomi.toString();
      b = b.substring(1, b.length - 1);
      c = kanjis[indexes[2]].kunyomi.isEmpty
          ? '[すき]'
          : kanjis[indexes[2]].kunyomi.toString();
      c = c.substring(1, c.length - 1);

      questions.add(
        Question(
          targetedKanji: kanjis[i],
          mockChoices: <String>[a, b, c],
          questionType: QuestionType.kanjiToHiragana,
        ),
      );
    }
  }

  final Quiz quiz = Quiz.from(questions);

  return quiz;
}

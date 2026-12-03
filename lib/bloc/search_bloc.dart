import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/utils/string_extension.dart';
import 'package:rxdart/rxdart.dart';

enum SearchFor { meaning, pronunciation, kanji }

class SearchBloc {
  final BehaviorSubject<List<Kanji>> _resultsFetcher =
      BehaviorSubject<List<Kanji>>();

  Stream<List<Kanji>> get results => _resultsFetcher.stream;

  List<Kanji> get _allKanjisList => KanjiBloc.instance.allKanjisList;

  Map<String, Kanji> get _allKanjisMap => KanjiBloc.instance.allKanjisMap;

  void clear() {
    _resultsFetcher.drain<void>();
    _resultsFetcher.sink.add(<Kanji>[]);
  }

  void search(String text) {
    if (text.isEmpty) {
      _resultsFetcher.sink.add(_allKanjisList);
      return;
    }

    final Set<Kanji> kanjiSet = <Kanji>{};
    String hiraganaText = '';
    String katakanaText = '';

    if (text.isAllKanji()) {
      for (final int i in Iterable<int>.generate(text.length)) {
        final String kanjiStr = text[i];
        if (_allKanjisMap.containsKey(kanjiStr)) {
          kanjiSet.add(_allKanjisMap[kanjiStr]!);
        }
      }

      _resultsFetcher.add(kanjiSet.toList());
      return;
    } else if (text.isAllLatin()) {
      for (final Kanji kanji in _allKanjisList) {
        if (kanji.meaning.contains(text)) {
          kanjiSet.add(kanji);
        }
      }

      _resultsFetcher.add(kanjiSet.toList());
    }

    if (text.codeUnitAt(0) >= 12353 && text.codeUnitAt(0) <= 12447) {
      hiraganaText = text;
      katakanaText = text.toKatakana();
    } else if (text.codeUnitAt(0) >= 12448 && text.codeUnitAt(0) <= 12543) {
      katakanaText = text;
      hiraganaText = text.toHiragana();
    }

    for (final Kanji kanji in _allKanjisList) {
      if (hiraganaText.isEmpty) {
        if (kanji.meaning.contains(text)) {
          kanjiSet.add(kanji);
          continue;
        }

        bool matched = false;

        for (final Word word in kanji.onyomiWords) {
          if (word.meanings.contains(text)) {
            kanjiSet.add(kanji);
            matched = true;
            break;
          }
        }

        if (matched) continue;

        for (final Word word in kanji.kunyomiWords) {
          if (word.meanings.contains(text)) {
            kanjiSet.add(kanji);
            matched = true;
            break;
          }
        }

        if (matched) continue;
      }

      if (katakanaText.isNotEmpty) {
        final Iterable<String> onyomiMatch = kanji.onyomi.where(
          (String str) => str == katakanaText,
        );
        if (onyomiMatch.isNotEmpty) {
          kanjiSet.add(kanji);
          continue;
        }
      }

      if (hiraganaText.isNotEmpty) {
        final Iterable<String> kunyomiMatch = kanji.kunyomi.where(
          (String str) => str == hiraganaText,
        );
        if (kunyomiMatch.isNotEmpty) {
          kanjiSet.add(kanji);
          continue;
        }
      }

      if (hiraganaText.isEmpty) {
        final Iterable<Word> onyomiWords = kanji.onyomiWords.where(
          (Word word) =>
              word.meanings.contains(text) || word.wordText.contains(text),
        );
        if (onyomiWords.isNotEmpty) {
          kanjiSet.add(kanji);
          continue;
        }
        final Iterable<Word> kunyomiWords = kanji.kunyomiWords.where(
          (Word word) =>
              word.meanings.contains(text) || word.wordText.contains(text),
        );
        if (kunyomiWords.isNotEmpty) {
          kanjiSet.add(kanji);
          continue;
        }
      }
    }

    _resultsFetcher.sink.add(kanjiSet.toList());
  }

  void filter(
    Map<int, bool> jlptMap,
    Map<int, bool> gradeMap,
    Map<String, bool> radicalsMap,
  ) {
    final List<Kanji> list = <Kanji>[];

    clear();

    _filterKanjiStream(jlptMap, gradeMap, radicalsMap).listen((Kanji? kanji) {
      if (kanji == null) {
        _resultsFetcher.sink.add(_allKanjisList);
      } else {
        list
          ..add(kanji)
          ..sort((Kanji a, Kanji b) => a.strokes.compareTo(b.strokes));

        _resultsFetcher.sink.add(list);
      }
    });
  }

  Stream<Kanji?> _filterKanjiStream(
    Map<int, bool> jlptMap,
    Map<int, bool> gradeMap,
    Map<String, bool> radicalsMap,
  ) async* {
    final bool jlptIsEmpty = !jlptMap.containsValue(true);
    final bool gradeIsEmpty = !gradeMap.containsValue(true);
    final bool radicalIsEmpty = !radicalsMap.containsValue(true);

    if (jlptIsEmpty && gradeIsEmpty && radicalIsEmpty) {
      yield null;
    } else {
      for (final Kanji kanji in _allKanjisList) {
        if ((jlptIsEmpty || (jlptMap[kanji.jlpt] ?? false)) &&
            (gradeIsEmpty || (gradeMap[kanji.grade] ?? false)) &&
            (radicalIsEmpty || (radicalsMap[kanji.radicals] ?? false))) {
          yield kanji;
        }
      }
    }
  }

  void dispose() {
    _resultsFetcher.close();
  }
}

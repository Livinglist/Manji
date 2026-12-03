import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math';

import 'package:kanji_dictionary/resource/firebase_auth_provider.dart';
import 'package:kanji_dictionary/resource/repository.dart';
import 'package:kanji_dictionary/resource/siri_suggestions.dart';
import 'package:rxdart/rxdart.dart';

export 'package:kanji_dictionary/models/kanji.dart';
export 'package:kanji_dictionary/models/sentence.dart';
export 'package:kanji_dictionary/models/word.dart';

class KanjiBloc {
  KanjiBloc._();

  static final KanjiBloc instance = KanjiBloc._();

  final BehaviorSubject<List<Sentence>> _sentencesFetcher =
      BehaviorSubject<List<Sentence>>();
  final BehaviorSubject<List<Word>> _wordsFetcher =
      BehaviorSubject<List<Word>>();
  final BehaviorSubject<List<Kanji>> _kanjisFetcher =
      BehaviorSubject<List<Kanji>>();
  final BehaviorSubject<List<Kanji>> _allKanjisFetcher =
      BehaviorSubject<List<Kanji>>();
  final BehaviorSubject<Kanji> _singleKanjiFetcher = BehaviorSubject<Kanji>();
  final BehaviorSubject<Kanji> _randomKanjiFetcher = BehaviorSubject<Kanji>();
  final BehaviorSubject<List<Kanji>> _allFavKanjisFetcher =
      BehaviorSubject<List<Kanji>>();
  final BehaviorSubject<List<Kanji>> _allStarKanjisFetcher =
      BehaviorSubject<List<Kanji>>();
  final BehaviorSubject<List<Kanji>> _allKanjisByKanaFetcher =
      BehaviorSubject<List<Kanji>>();
  final BehaviorSubject<Kanji> _kanjiByKanaFetcher = BehaviorSubject<Kanji>();
  final Queue<BehaviorSubject<Kanji>> _singleKanjiFetchers =
      Queue<BehaviorSubject<Kanji>>();

  final List<Sentence> _sentences = <Sentence>[];
  List<String> _unloadedSentencesStr = <String>[];
  final List<Word> _words = <Word>[];
  List<Kanji> _kanjis = <Kanji>[];
  Map<String, Kanji> _allKanjisMap = <String, Kanji>{};
  Map<String, Kanji> _allFavKanjisMap = <String, Kanji>{};
  Map<String, Kanji> _allStarKanjisMap = <String, Kanji>{};

  Stream<List<Sentence>> get sentences => _sentencesFetcher.stream;
  Stream<List<Word>> get words => _wordsFetcher.stream;
  Stream<List<Kanji>> get kanjis => _kanjisFetcher.stream;
  Stream<List<Kanji>> get allKanjis => _allKanjisFetcher.stream;
  Stream<List<Kanji>> get allKanjisByKana => _allKanjisByKanaFetcher.stream;
  Stream<Kanji> get kanjiByKana => _kanjiByKanaFetcher.stream;
  Stream<Kanji> get kanji {
    if (_singleKanjiFetchers.isNotEmpty) {
      return _singleKanjiFetchers.last.stream;
    } else {
      _singleKanjiFetchers.add(BehaviorSubject<Kanji>()); //add a dummy
      return _singleKanjiFetchers.last.stream;
    }
  }

  Stream<Kanji> get randomKanji => _randomKanjiFetcher.stream;
  Stream<List<Kanji>> get allFavKanjis => _allFavKanjisFetcher.stream;
  Stream<List<Kanji>> get allStarKanjis => _allStarKanjisFetcher.stream;

  List<Kanji> get allKanjisList => _allKanjisMap.values.toList();
  Map<String, Kanji> get allKanjisMap => _allKanjisMap;

  void getRandomKanji() {
    final Random ran = Random(DateTime.now().millisecond);
    if (!_randomKanjiFetcher.isClosed && _allKanjisMap.isNotEmpty) {
      Kanji kanji;
      do {
        kanji = _allKanjisMap.values.elementAt(
          ran.nextInt(_allKanjisMap.length),
        );
      } while (kanji.jlptLevel == null);
      _randomKanjiFetcher.sink.add(kanji);
    }
  }

  void fetchSentencesByKanji(String kanjiStr) {
    _sentences.clear();
    repo.fetchSentencesByKanji(kanjiStr).listen((Sentence? sentence) {
      if (sentence != null && !_sentencesFetcher.isClosed) {
        _sentences.add(sentence);
        _sentencesFetcher.sink.add(_sentences);
      }
    });
  }

  void fetchWordsByKanji(String kanji) {
    _words.clear();
    repo.fetchWordsByKanji(kanji).listen((Word word) {
      if (!_wordsFetcher.isClosed) {
        _words.add(word);
        _wordsFetcher.sink.add(_words);
      }
    });
  }

  void fetchKanjisByJLPTLevel(JLPTLevel jlptLevel) {
    Future<List<Kanji>>(() {
      final List<Kanji> targetKanjis = _allKanjisMap.values
          .where((Kanji kanji) => kanji.jlptLevel == jlptLevel)
          .toList();
      return targetKanjis;
    }).then((List<Kanji> kanjis) {
      _kanjis = kanjis;
      if (!_kanjisFetcher.isClosed) {
        _kanjisFetcher.add(_kanjis);
      }
    });
  }

  void fetchKanjisByKanjiStrs(List<String> kanjiStrs) {
    if (!_kanjisFetcher.isClosed) {
      _kanjisFetcher.add(
        kanjiStrs
            .where((String str) => str.length == 1)
            .map((String str) => _allKanjisMap[str])
            .whereType<Kanji>()
            .toList(),
      );
    }
  }

  void getAllKanjis() {
    repo.getAllKanjisFromDB().then((List<Kanji> kanjis) {
      if (kanjis.isNotEmpty) {
        _allKanjisMap = Map<String, Kanji>.fromEntries(
          kanjis.map(
            (Kanji kanji) => MapEntry<String, Kanji>(kanji.kanji, kanji),
          ),
        );
        _allKanjisFetcher.sink.add(_allKanjisMap.values.toList());
        getRandomKanji();

        final List<String> allFavKanjiStrs = repo.getAllFavKanjiStrs();
        _allFavKanjisMap = Map<String, Kanji>.fromEntries(
          allFavKanjiStrs
              .where((String str) => _allKanjisMap.containsKey(str))
              .map(
                (String str) =>
                    MapEntry<String, Kanji>(str, _allKanjisMap[str]!),
              ),
        );
        _allFavKanjisFetcher.sink.add(_allFavKanjisMap.values.toList());

        final List<String> allStarKanjiStrs = repo.getAllStarKanjiStrs();
        _allStarKanjisMap = Map<String, Kanji>.fromEntries(
          allStarKanjiStrs
              .where((String str) => _allKanjisMap.containsKey(str))
              .map(
                (String str) =>
                    MapEntry<String, Kanji>(str, _allKanjisMap[str]!),
              ),
        );
        _allStarKanjisFetcher.sink.add(_allStarKanjisMap.values.toList());
      }
    });
  }

  Future<void> addSuggestion(Kanji kanji) async {
    return FlutterSiriSuggestions.instance.buildActivity(
      FlutterSiriActivity(
        kanji.kanji,
        kanji.kanji,
        contentDescription: kanji.meaning,
        suggestedInvocationPhrase: 'open my app',
      ),
    );
  }

  Stream<Kanji> findKanjiByKana(String kana, Yomikata yomikata) async* {
    if (yomikata == Yomikata.kunyomi) {
      for (final Kanji kanji in _allKanjisFetcher.stream.value) {
        if (kanji.kunyomi.contains(kana)) {
          yield kanji;
        }
      }
    } else {
      for (final Kanji kanji in _allKanjisFetcher.stream.value) {
        if (kanji.onyomi.contains(kana)) {
          yield kanji;
        }
      }
    }
  }

  Future<void> getSentencesByKanji(String kanjiStr) async {
    final String? jsonStr = await repo.getSentencesJsonStringByKanji(kanjiStr);
    if (jsonStr != null) {
      final List<String> list = (jsonDecode(jsonStr) as List<dynamic>)
          .cast<String>();
      final List<Sentence> sentences = await jsonToSentences(
        list.sublist(0, list.length < 5 ? list.length : 5),
      );

      list.removeRange(0, list.length < 5 ? list.length : 5);

      _unloadedSentencesStr = list;

      _sentences.addAll(sentences);

      if (!_sentencesFetcher.isClosed) {
        _sentencesFetcher.sink.add(_sentences);
      }
    }
  }

  Future<void> getMoreSentencesByKanji() async {
    final List<Sentence> sentences = await jsonToSentences(
      _unloadedSentencesStr.sublist(
        0,
        _unloadedSentencesStr.length < 10 ? _unloadedSentencesStr.length : 10,
      ),
    );

    _unloadedSentencesStr.removeRange(
      0,
      _unloadedSentencesStr.length < 10 ? _unloadedSentencesStr.length : 10,
    );

    _sentences.addAll(sentences);

    if (!_sentencesFetcher.isClosed) {
      _sentencesFetcher.sink.add(_sentences);
    }
  }

  void resetSentencesFetcher() {
    _sentencesFetcher.drain<void>();
    _sentences.clear();
    _unloadedSentencesStr.clear();
  }

  void getKanjiInfoByKanjiStr(String kanjiStr) {
    final BehaviorSubject<Kanji> fetcher = BehaviorSubject<Kanji>();
    _singleKanjiFetchers.add(fetcher);
    final Kanji? kanji = _allKanjisMap[kanjiStr];
    if (kanji != null && !_singleKanjiFetchers.last.isClosed) {
      _singleKanjiFetchers.last.add(kanji);
    } else {
      _singleKanjiFetchers.last.addError('No data found');
    }
  }

  void updateKanji(Kanji kanji, {bool isDeleted = false}) {
    _allKanjisMap[kanji.kanji] = kanji;
    _allKanjisFetcher.sink.add(_allKanjisMap.values.toList());
    _singleKanjiFetchers.last.sink.add(kanji);
    repo.updateKanji(kanji, isDeleted: isDeleted);
  }

  void addFav(String kanjiStr) {
    final List<String> allFav = _allFavKanjisMap.keys.toList();
    final Kanji? kanji = _allKanjisMap[kanjiStr];
    if (kanji != null && !allFav.contains(kanjiStr)) {
      _allFavKanjisMap[kanjiStr] = kanji;
      _allFavKanjisFetcher.sink.add(_allFavKanjisMap.values.toList());
      repo.addFav(kanjiStr);

      if (FirebaseAuth.instance.currentUser != null) {
        repo.uploadFavKanjis(_allFavKanjisMap.keys.toList());
      }
    }
  }

  void removeFav(String kanjiStr) {
    _allFavKanjisMap.remove(kanjiStr);
    _allFavKanjisFetcher.sink.add(_allFavKanjisMap.values.toList());
    repo.removeFav(kanjiStr);

    if (FirebaseAuth.instance.currentUser != null) {
      repo.removeFavKanjiFromCloud(kanjiStr);
    }
  }

  bool getIsFaved(String kanji) {
    return _allFavKanjisMap.containsKey(kanji);
  }

  void addStar(String kanjiStr) {
    final List<String> allStar = _allStarKanjisMap.keys.toList();
    final Kanji? kanji = _allKanjisMap[kanjiStr];
    if (kanji != null && !allStar.contains(kanjiStr)) {
      _allStarKanjisMap[kanjiStr] = kanji;
      _allStarKanjisFetcher.sink.add(_allStarKanjisMap.values.toList());
      repo.addStar(kanjiStr);

      if (FirebaseAuth.instance.currentUser != null) {
        repo.uploadMarkedKanjis(_allStarKanjisMap.keys.toList());
      }
    }
  }

  void removeStar(String kanjiStr) {
    _allStarKanjisMap.remove(kanjiStr);
    _allStarKanjisFetcher.sink.add(_allStarKanjisMap.values.toList());
    repo.removeStar(kanjiStr);

    if (FirebaseAuth.instance.currentUser != null) {
      repo.removeMarkedKanjiFromCloud(kanjiStr);
    }
  }

  bool getIsStared(String kanji) {
    return _allStarKanjisMap.containsKey(kanji);
  }

  void reset() {
    //_singleKanjiFetcher.drain<void>();
    if (_singleKanjiFetchers.isNotEmpty) _singleKanjiFetchers.removeLast();
  }

  Kanji? getKanjiInfo(String kanjiStr) {
    return _allKanjisMap[kanjiStr];
  }

  void updateTimeStampsForSingleKanji(Kanji kanji) =>
      repo.updateKanjiStudiedTimeStamps(kanji);

  void updateTimeStampsForKanjis(List<Kanji> kanjis) {
    for (final Kanji i in kanjis) {
      updateTimeStampsForSingleKanji(i);
    }
  }

  List<String> get getAllFavKanjis => _allFavKanjisMap.keys.toList();

  List<String> get getAllMarkedKanjis => _allStarKanjisMap.keys.toList();

  void dispose() {
    _sentencesFetcher.close();
    _wordsFetcher.close();
    _kanjisFetcher.close();
    _allKanjisFetcher.close();
    _randomKanjiFetcher.close();
    _allFavKanjisFetcher.close();
    _allStarKanjisFetcher.close();
    _singleKanjiFetcher.close();
    _allKanjisByKanaFetcher.close();
    _kanjiByKanaFetcher.close();
  }
}

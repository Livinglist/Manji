import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kanji_dictionary/resource/constants.dart';
import 'package:kanji_dictionary/resource/repository.dart';
import 'package:rxdart/rxdart.dart';

export 'package:kanji_dictionary/models/kanji.dart';
export 'package:kanji_dictionary/models/sentence.dart';
export 'package:kanji_dictionary/models/word.dart';

class SentenceBloc {
  /// Initializes pagination with 10 sentences per page by default.
  SentenceBloc({this._length = 10}) : _currentPage = 0, _isFetching = false;

  final BehaviorSubject<List<Sentence>> _sentencesFetcher =
      BehaviorSubject<List<Sentence>>();
  final BehaviorSubject<bool?> _isFetchingFetcher = BehaviorSubject<bool?>();

  final List<Sentence> _sentences = <Sentence>[];
  List<String> _unloadedSentencesStr = <String>[];

  Stream<List<Sentence>> get sentences => _sentencesFetcher.stream;

  Stream<bool?> get isFetching => _isFetchingFetcher.stream;

  bool? _isFetching;
  bool _allFetched = false;

  /// Used for pagination.
  final int _length;

  /// Used for pagination for fetching sentences from Jisho.org.
  int _currentPage;

  /// Used as a start point for a range of sentences.
  DocumentSnapshot<Map<String, dynamic>>? lastDoc;

  /// Kanji for which example sentences are being fetched.
  String _kanjiStr = '';

  /// Fetch sentences from Jisho.org by a word.
  void fetchSentencesByWords(String str) {
    _sentences.clear();
    _isFetching = true;
    _isFetchingFetcher.sink.add(_isFetching);

    repo
        .fetchSentencesByKanji(str)
        .listen((Sentence? sentence) {
          if (sentence == null) {
            _allFetched = true;
            _isFetching = null;
            _isFetchingFetcher.sink.add(_isFetching);
            _sentencesFetcher.sink.add(<Sentence>[]);
          } else if (!_sentencesFetcher.isClosed) {
            _sentences.add(sentence);
            _sentencesFetcher.sink.add(_sentences);
          }
        })
        .onDone(() {
          _isFetching = false;
          _isFetchingFetcher.sink.add(_isFetching);

          _currentPage++;
        });
  }

  /// Fetch sentences from Jisho.org by a word.
  void fetchMoreSentencesByWordFromJisho(String str) {
    if (!_allFetched && _isFetching != true) {
      _isFetching = true;
      _isFetchingFetcher.sink.add(_isFetching);
      repo
          .fetchSentencesByKanji(str, currentPage: _currentPage)
          .listen((Sentence? sentence) {
            if (sentence == null) {
              _allFetched = true;
              _isFetching = null;
              _isFetchingFetcher.sink.add(_isFetching);
            } else if (!_sentencesFetcher.isClosed) {
              _sentences.add(sentence);
              _sentencesFetcher.sink.add(_sentences);
            }
          })
          .onDone(() {
            if (!_allFetched) {
              _isFetching = false;
              _isFetchingFetcher.sink.add(_isFetching);

              _currentPage++;
            }
          });
    }
  }

  /// Fetch sentences from Jisho.org by a kanji.
  void fetchSentencesByKanjiFromJisho(String kanjiStr) {
    _sentences.clear();
    repo.fetchSentencesByKanji(kanjiStr).listen((Sentence? sentence) {
      if (sentence != null && !_sentencesFetcher.isClosed) {
        _sentences.add(sentence);
        _sentencesFetcher.sink.add(_sentences);
      }
    });
  }

  /// Fetch sentences from Firebase.
  void fetchSentencesByKanjiFromFirebase(
    String kanji, {
    bool shouldClear = true,
  }) {
    if (shouldClear) _sentences.clear();

    Query<Map<String, dynamic>> ref;

    if (lastDoc == null) {
      ref = FirebaseFirestore.instance
          .collection('sentences2')
          .doc(kanji)
          .collection(Keys.sentencesKey)
          .orderBy(Keys.textKey)
          .limit(_length);
    } else {
      ref = FirebaseFirestore.instance
          .collection('sentences2')
          .doc(kanji)
          .collection(Keys.sentencesKey)
          .orderBy(Keys.textKey)
          .startAfterDocument(lastDoc!)
          .limit(_length);
    }

    ref.get().then((QuerySnapshot<Map<String, dynamic>> snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final List<Sentence> sentences =
            snapshot.docs
                .map(
                  (QueryDocumentSnapshot<Map<String, dynamic>> e) =>
                      Sentence.fromMap(e.data()),
                )
                .toList()
              ..removeWhere(
                (Sentence e) =>
                    _sentences.any((Sentence s) => e.text == s.text),
              );

        _sentences.addAll(sentences);
        _sentencesFetcher.sink.add(_sentences);
        lastDoc = snapshot.docs.last;
      }
    });
  }

  /// Fetch more sentences from Firebase.
  void fetchMoreSentencesByKanji(String kanji) {
    final Query<Map<String, dynamic>> ref = FirebaseFirestore.instance
        .collection('sentences2')
        .doc(kanji)
        .collection(Keys.sentencesKey)
        .orderBy(Keys.textKey)
        .startAfterDocument(lastDoc!)
        .limit(_length);

    ref.get().then((QuerySnapshot<Map<String, dynamic>> snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final List<Sentence> sentences = snapshot.docs
            .map(
              (QueryDocumentSnapshot<Map<String, dynamic>> e) =>
                  Sentence.fromMap(e.data()),
            )
            .toList();
        _sentences.addAll(sentences);
        _sentencesFetcher.sink.add(_sentences);
        lastDoc = snapshot.docs.last;
      }
    });
  }

  /// Fetch sentences from Firebase.
  void fetchSentencesByWordFromFirebase(String word) {
    _sentences.clear();
    if (word.length > 1) {
      final Query<Map<String, dynamic>> ref = FirebaseFirestore.instance
          .collection('wordSentences')
          .doc(word)
          .collection(Keys.sentencesKey)
          .orderBy(Keys.textKey)
          .limit(_length);
      ref.get().then((QuerySnapshot<Map<String, dynamic>> snapshot) {
        if (snapshot.docs.isNotEmpty) {
          final List<Sentence> sentences = snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> e) =>
                    Sentence.fromMap(e.data()),
              )
              .toList();
          _sentences.addAll(sentences);
          _sentencesFetcher.sink.add(_sentences);
          lastDoc = snapshot.docs.last;
        }
      });
    } else {
      fetchSentencesByKanjiFromFirebase(word);
    }
  }

  /// Fetch more sentences from Firebase.
  void fetchMoreSentencesByWord(String word) {
    if (word.length > 1) {
      final Query<Map<String, dynamic>> ref = FirebaseFirestore.instance
          .collection('wordSentences')
          .doc(word)
          .collection(Keys.sentencesKey)
          .orderBy(Keys.textKey)
          .startAfterDocument(lastDoc!)
          .limit(_length);

      ref.get().then((QuerySnapshot<Map<String, dynamic>> snapshot) {
        if (snapshot.docs.isNotEmpty) {
          final List<Sentence> sentences = snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> e) =>
                    Sentence.fromMap(e.data()),
              )
              .toList();
          _sentences.addAll(sentences);
          _sentencesFetcher.sink.add(_sentences);
          lastDoc = snapshot.docs.last;
        }
      });
    } else {
      fetchMoreSentencesByKanji(word);
    }
  }

  /// Get a single sentence from the local database.
  Future<void> getRandomSentenceByKanji(String kanjiStr) async {
    final String? jsonStr = await repo.getSentencesJsonStringByKanji(kanjiStr);
    if (jsonStr != null) {
      final List<String> list = (jsonDecode(jsonStr) as List<dynamic>)
          .cast<String>();
      if (list.isEmpty) return;
      final int randomIndex = Random().nextInt(list.length);
      final Sentence sentence = Sentence.fromMap(
        jsonDecode(list.elementAt(randomIndex)) as Map<String, dynamic>,
      );

      _unloadedSentencesStr = list;

      _sentences.add(sentence);

      if (!_sentencesFetcher.isClosed) {
        _sentencesFetcher.sink.add(_sentences);
      }
    }
  }

  /// Get sentences from the local database.
  Future<void> getSentencesByKanji(String kanjiStr) async {
    _kanjiStr = kanjiStr;
    final String? jsonStr = await repo.getSentencesJsonStringByKanji(kanjiStr);
    if (jsonStr != null) {
      final List<String> list = (jsonDecode(jsonStr) as List<dynamic>)
          .cast<String>();
      final List<Sentence> sentences = await jsonToSentences(
        list.sublist(0, list.length < 5 ? list.length : 5),
      );

      list.removeRange(0, list.length < 5 ? list.length : 5);

      _unloadedSentencesStr = list;

      if (!_sentencesFetcher.isClosed) {
        _sentences.addAll(sentences);
        _sentencesFetcher.sink.add(_sentences);
      }
    }
  }

  /// Get more sentences from the local database.
  Future<void> getMoreSentencesByKanji() async {
    final List<Sentence> sentences = await jsonToSentences(
      _unloadedSentencesStr.sublist(
        0,
        _unloadedSentencesStr.length < 10 ? _unloadedSentencesStr.length : 10,
      ),
    );

    if (sentences.isEmpty) {
      fetchSentencesByKanjiFromFirebase(_kanjiStr, shouldClear: false);
      return;
    }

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

  void dispose() {
    _sentencesFetcher.close();
    _isFetchingFetcher.close();
  }
}

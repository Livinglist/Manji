import 'dart:convert';

import 'package:kanji_dictionary/resource/repository.dart';
import 'package:kanji_dictionary/utils/list_extension.dart';
import 'package:rxdart/rxdart.dart';

export 'package:kanji_dictionary/models/kanji.dart';
export 'package:kanji_dictionary/models/kanji_list.dart';

class KanjiListBloc {
  static final KanjiListBloc instance = KanjiListBloc();

  final BehaviorSubject<List<KanjiList>> _kanjiListsFetcher =
      BehaviorSubject<List<KanjiList>>();

  Stream<List<KanjiList>> get kanjiLists => _kanjiListsFetcher.stream;

  static List<KanjiList>? _cachedKanjiLists;

  List<KanjiList> get _kanjiLists =>
      _cachedKanjiLists ??= repo.getAllKanjiList();

  List<KanjiList> get allKanjiLists {
    final List<KanjiList> lists = _kanjiLists;
    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.add(lists);
    return lists;
  }

  void init() {
    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.add(_kanjiLists);
  }

  void changeName(KanjiList kanjiList, String newName) {
    final KanjiList temp = _kanjiLists.singleWhere(
      (KanjiList list) => list.uid == kanjiList.uid,
    )..name = newName;
    repo
      ..updateKanjiListName(temp)
      ..uploadKanjiList(kanjiList);
  }

  void addWord(KanjiList kanjiList, Word word) {
    final KanjiList temp = _kanjiLists.singleWhere(
      (KanjiList list) => list == kanjiList,
    );
    final String jsonStr = jsonEncode(word.toMap());
    temp.kanjiStrs.add(jsonStr);
    repo.updateKanjiListKanjis(temp);
    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.sink.add(_kanjiLists);
    repo.uploadKanjiList(kanjiList);
  }

  void addSentence(KanjiList kanjiList, Sentence sentence) {
    final KanjiList temp = _kanjiLists.singleWhere(
      (KanjiList list) => list == kanjiList,
    );
    final String jsonStr = jsonEncode(sentence.toMap());
    temp.kanjiStrs.add(jsonStr);
    repo.updateKanjiListKanjis(temp);
    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.sink.add(_kanjiLists);
    repo.uploadKanjiList(kanjiList);
  }

  void addKanji(KanjiList kanjiList, String kanjiStr) {
    final KanjiList temp = _kanjiLists.singleWhere(
      (KanjiList list) => list == kanjiList,
    );
    temp.kanjiStrs.add(kanjiStr);
    repo.updateKanjiListKanjis(temp);
    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.sink.add(_kanjiLists);
    repo.uploadKanjiList(kanjiList);
  }

  void removeWord(KanjiList kanjiList, Word word) {
    final KanjiList temp = _kanjiLists.singleWhere(
      (KanjiList list) => list == kanjiList,
    );
    final String jsonStr = jsonEncode(word.toMap());
    temp.kanjiStrs.remove(jsonStr);
    repo.updateKanjiListKanjis(temp);
    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.sink.add(_kanjiLists);
    repo.uploadKanjiList(kanjiList);
  }

  void removeSentence(KanjiList kanjiList, Sentence sentence) {
    final KanjiList temp = _kanjiLists.singleWhere(
      (KanjiList list) => list == kanjiList,
    );
    final String jsonStr = jsonEncode(sentence.toMap());
    temp.kanjiStrs.remove(jsonStr);
    repo.updateKanjiListKanjis(temp);
    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.sink.add(_kanjiLists);
    repo.uploadKanjiList(kanjiList);
  }

  void removeKanji(KanjiList kanjiList, String kanjiStr) {
    final KanjiList temp = _kanjiLists.singleWhere(
      (KanjiList list) => list == kanjiList,
    );
    temp.kanjiStrs.remove(kanjiStr);
    repo.updateKanjiListKanjis(temp);
    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.sink.add(_kanjiLists);
    repo.uploadKanjiList(kanjiList);
  }

  void addKanjiList(String listName) {
    while (_kanjiLists.containsWhere((KanjiList e) => e.name == listName) ==
        true) {
      final RegExp regex = RegExp(r' [0-9]*$');
      final RegExpMatch? match = regex.firstMatch(listName);
      if (match != null) {
        final int num = int.parse(match.group(0)!.trim()) + 1;
        listName = listName.replaceRange(
          listName.length - 1,
          listName.length,
          num.toString(),
        );
      } else {
        listName = '${listName.trim()} 1';
      }
    }
    final KanjiList temp = KanjiList(name: listName, kanjiStrs: <String>[]);
    _kanjiLists.add(temp);
    repo.addKanjiList(temp);
    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.sink.add(_kanjiLists);
    repo.uploadKanjiList(temp);
  }

  void deleteKanjiList(KanjiList kanjiList) {
    _kanjiLists.remove(kanjiList);
    repo.deleteKanjiList(kanjiList);
    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.sink.add(_kanjiLists);
    repo.deleteKanjiListFromFirebase(kanjiList);
  }

  bool isInList(KanjiList list, String kanjiStr) {
    return _kanjiLists
        .singleWhere((KanjiList li) => li == list)
        .kanjiStrs
        .contains(kanjiStr);
  }

  void clearThenAddKanjiLists(List<KanjiList> kanjiLists) {
    init();
    for (final KanjiList list in kanjiLists) {
      if (_kanjiLists.contains(list)) {
        final List<String> remoteKanjis = list.kanjiStrs;
        final List<String> localKanjis = _kanjiLists
            .singleWhere((KanjiList e) => e == list)
            .kanjiStrs;
        final List<String> mergedKanjis = <String>{
          ...remoteKanjis,
          ...localKanjis,
        }.toList();
        list.kanjiStrs = mergedKanjis;

        repo.deleteKanjiList(list);
      } else {
        _kanjiLists.add(list);
      }
      repo.addKanjiList(list);
    }

    for (final KanjiList list in _kanjiLists) {
      if (kanjiLists.contains(list) == false) {
        repo.deleteKanjiList(list);
      }
    }

    if (!_kanjiListsFetcher.isClosed) _kanjiListsFetcher.sink.add(_kanjiLists);
  }

  void dispose() {
    _kanjiListsFetcher.close();
  }
}

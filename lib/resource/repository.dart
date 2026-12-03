import 'package:kanji_dictionary/models/kana.dart';
import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/models/kanji_list.dart';
import 'package:kanji_dictionary/models/question.dart';
import 'package:kanji_dictionary/models/sentence.dart';
import 'package:kanji_dictionary/models/word.dart';
import 'package:kanji_dictionary/resource/db_provider.dart';
import 'package:kanji_dictionary/resource/firebase_api_provider.dart';
import 'package:kanji_dictionary/resource/firestore_provider.dart';
import 'package:kanji_dictionary/resource/jisho_api_provider.dart';
import 'package:kanji_dictionary/resource/shared_preferences_provider.dart';

export 'package:kanji_dictionary/models/kana.dart';
export 'package:kanji_dictionary/models/kanji.dart';
export 'package:kanji_dictionary/models/kanji_list.dart';
export 'package:kanji_dictionary/models/question.dart';
export 'package:kanji_dictionary/models/sentence.dart';
export 'package:kanji_dictionary/models/word.dart';

class Repository {
  final JishoApiProvider _jishoApiProvider = JishoApiProvider();
  final FirebaseApiProvider _firebaseApiProvider = FirebaseApiProvider();
  final SharedPreferencesProvider _prefsProvider = SharedPreferencesProvider();

  Stream<Sentence?> fetchSentencesByKanji(
    String kanji, {
    int currentPage = 0,
  }) =>
      _jishoApiProvider.fetchSentencesByKanji(kanji, currentPage: currentPage);

  Stream<Word> fetchWordsByKanji(String kanji) =>
      _jishoApiProvider.fetchWordsByKanji(kanji);

  Stream<Kanji?> fetchKanjisByJLPTLevel(JLPTLevel jlptLevel) =>
      _jishoApiProvider.fetchKanjisByJLPTLevel(jlptLevel);

  Future<List<Kanji>> getAllKanjisFromDB() => DBProvider.db.getAllKanjis();

  Future<String?> getSentencesJsonStringByKanji(String kanjiStr) =>
      DBProvider.db.getSentencesJsonStringByKanji(kanjiStr);

  Future<dynamic> updateKanjiStudiedTimeStamps(Kanji kanji) =>
      DBProvider.db.updateKanjiStudiedTimeStamps(kanji);

  Future<dynamic> checkForUpdate(Map<String, Kanji> allLocalKanjis) =>
      _firebaseApiProvider.checkForUpdate(allLocalKanjis);

  void updateKanji(Kanji kanji, {bool isDeleted = false}) {
    DBProvider.db.updateKanji(kanji);

    //If user did not delete from but added a new word to database,
    // upload to firebase
    if (!isDeleted) {
      _firebaseApiProvider.uploadUserModifiedKanji(kanji);
    }
  }

  Future<dynamic> updateKanjiToFirestore(Kanji kanji) =>
      _firebaseApiProvider.uploadUserModifiedKanji(kanji);

  Future<bool> getIsUpdated() => _firebaseApiProvider.getIsUpdated();

  Future<dynamic> fetchUpdates() => _firebaseApiProvider.fetchUpdates();

  List<String> getAllFavKanjiStrs() => _prefsProvider.getAllFavKanjiStrs();

  void addFav(String kanjiStr) => _prefsProvider.addFav(kanjiStr);

  void removeFav(String kanjiStr) => _prefsProvider.removeFav(kanjiStr);

  List<String> getAllStarKanjiStrs() => _prefsProvider.getAllStarKanjiStrs();

  void addStar(String kanjiStr) => _prefsProvider.addStar(kanjiStr);

  void removeStar(String kanjiStr) => _prefsProvider.removeStar(kanjiStr);

  Future<List<Hiragana>> getAllHiragana() => DBProvider.db.getAllHiragana();

  Future<List<Katakana>> getAllKatakana() => DBProvider.db.getAllKatakana();

  List<KanjiList> getAllKanjiList() => _prefsProvider.getAllKanjiLists();

  void updateKanjiListName(KanjiList kanjiList) =>
      _prefsProvider.updateKanjiListName(kanjiList);

  void updateKanjiListKanjis(KanjiList kanjiList) =>
      _prefsProvider.updateKanjiListKanjis(kanjiList);

  void deleteKanjiList(KanjiList kanjiList) =>
      _prefsProvider.deleteKanjiList(kanjiList);

  void addKanjiList(KanjiList kanjiList) =>
      _prefsProvider.addKanjiList(kanjiList);

  bool getIsFirstTimeUser() => _prefsProvider.getIsFirstTimeUser();

  Future<List<Question>> getIncorrectQuestions() =>
      DBProvider.db.getIncorrectQuestions();

  Future<dynamic> addIncorrectQuestions(List<Question> qs) =>
      DBProvider.db.addIncorrectQuestions(qs);

  Future<dynamic> deleteIncorrectQuestion(Question q) =>
      DBProvider.db.deleteIncorrectQuestion(q);

  Future<dynamic> uploadFavKanjis(List<String> kanjis) =>
      FirestoreProvider.instance.uploadFavKanjis(kanjis);

  Future<dynamic> uploadMarkedKanjis(List<String> kanjis) =>
      FirestoreProvider.instance.uploadMarkedKanjis(kanjis);

  Future<dynamic> uploadKanjiList(KanjiList kanjiList) =>
      FirestoreProvider.instance.uploadKanjiList(kanjiList);

  Future<dynamic> deleteKanjiListFromFirebase(KanjiList kanjiList) =>
      FirestoreProvider.instance.deleteKanjiList(kanjiList);

  Future<List<String>> fetchFavKanjis() =>
      FirestoreProvider.instance.fetchFavKanjis();

  Future<List<String>> fetchMarkedKanjis() =>
      FirestoreProvider.instance.fetchMarkedKanjis();

  Stream<KanjiList> fetchKanjiLists() =>
      FirestoreProvider.instance.fetchKanjiLists();

  Future<dynamic> removeFavKanjiFromCloud(String kanji) =>
      FirestoreProvider.instance.removeFavKanji(kanji);

  Future<dynamic> removeMarkedKanjiFromCloud(String kanji) =>
      FirestoreProvider.instance.removeMarkedKanji(kanji);
}

final Repository repo = Repository();

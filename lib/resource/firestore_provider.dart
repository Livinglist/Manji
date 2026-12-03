import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/bloc/kanji_list_bloc.dart';
import 'package:kanji_dictionary/resource/shared_preferences_provider.dart';

class FirestoreProvider {
  FirestoreProvider._();

  static final FirestoreProvider instance = FirestoreProvider._();

  static String get _uid {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in to sync your data.');
    return uid;
  }

  Future<void> removeFavKanji(String kanji) async {
    return FirebaseFirestore.instance
        .collection(usersKey)
        .doc(_uid)
        .update(<Object, Object?>{
          favKanjisKey: FieldValue.arrayRemove(<dynamic>[kanji]),
        })
        .whenComplete(_updateTimestamp);
  }

  Future<void> removeMarkedKanji(String kanji) async {
    return FirebaseFirestore.instance
        .collection(usersKey)
        .doc(_uid)
        .update(<Object, Object?>{
          markedKanjisKey: FieldValue.arrayRemove(<dynamic>[kanji]),
        })
        .whenComplete(_updateTimestamp);
  }

  Future<void> uploadFavKanjis(List<String> kanjis) async {
    return FirebaseFirestore.instance
        .collection(usersKey)
        .doc(_uid)
        .update(<Object, Object?>{favKanjisKey: FieldValue.arrayUnion(kanjis)})
        .whenComplete(_updateTimestamp);
  }

  Future<void> uploadMarkedKanjis(List<String> kanjis) async {
    return FirebaseFirestore.instance
        .collection(usersKey)
        .doc(_uid)
        .update(<Object, Object?>{
          markedKanjisKey: FieldValue.arrayUnion(kanjis),
        })
        .whenComplete(_updateTimestamp);
  }

  Future<void> uploadKanjiList(KanjiList kanjiList) async {
    if (FirebaseAuth.instance.currentUser != null) {
      final DocumentSnapshot<Map<String, dynamic>> snapshot =
          await FirebaseFirestore.instance
              .collection(usersKey)
              .doc(_uid)
              .collection(kanjiListsKey)
              .doc(kanjiList.uid)
              .get();
      if (snapshot.exists) {
        return FirebaseFirestore.instance
            .collection(usersKey)
            .doc(_uid)
            .collection(kanjiListsKey)
            .doc(kanjiList.uid)
            .update(<Object, Object?>{
              kanjiListUidKey: kanjiList.uid,
              kanjiListNameKey: kanjiList.name,
              kanjiListKanjisKey: kanjiList.kanjiStrs,
            })
            .whenComplete(_updateTimestamp);
      }
      return FirebaseFirestore.instance
          .collection(usersKey)
          .doc(_uid)
          .collection(kanjiListsKey)
          .doc(kanjiList.uid)
          .set(<String, dynamic>{
            kanjiListUidKey: kanjiList.uid,
            kanjiListNameKey: kanjiList.name,
            kanjiListKanjisKey: kanjiList.kanjiStrs,
          })
          .whenComplete(_updateTimestamp);
    }
  }

  Future<List<String>> fetchFavKanjis() async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await FirebaseFirestore.instance.collection(usersKey).doc(_uid).get();
    return ((snapshot.data()?[favKanjisKey] as List<dynamic>?) ?? <String>[])
        .cast<String>();
  }

  Future<List<String>> fetchMarkedKanjis() async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await FirebaseFirestore.instance.collection(usersKey).doc(_uid).get();
    return ((snapshot.data()?[markedKanjisKey] as List<dynamic>?) ?? <String>[])
        .cast<String>();
  }

  Stream<KanjiList> fetchKanjiLists() async* {
    final QuerySnapshot<Map<String, dynamic>> snapshots =
        await FirebaseFirestore.instance
            .collection(usersKey)
            .doc(_uid)
            .collection(kanjiListsKey)
            .get();
    for (final QueryDocumentSnapshot<Map<String, dynamic>> snapshot
        in snapshots.docs) {
      final KanjiList kanjiList = KanjiList.fromMap(snapshot.data());
      yield kanjiList;
    }
  }

  Future<void> deleteKanjiList(KanjiList kanjiList) async {
    if (FirebaseAuth.instance.currentUser != null) {
      return FirebaseFirestore.instance
          .collection(usersKey)
          .doc(_uid)
          .collection(kanjiListsKey)
          .doc(kanjiList.uid)
          .delete()
          .whenComplete(_updateTimestamp);
    }
  }

  Future<void> _updateTimestamp() async {
    return FirebaseFirestore.instance.collection(usersKey).doc(_uid).set(
      <String, dynamic>{
        lastUpdatedAtKey: DateTime.now().millisecondsSinceEpoch,
      },
      SetOptions(merge: true),
    );
  }

  Future<bool> isUpgradable() async {
    final int? lastFetchedAt = SharedPreferencesProvider.instance.lastFetchedAt;
    final int? lastUpdatedAt = await FirebaseFirestore.instance
        .collection(usersKey)
        .doc(_uid)
        .get()
        .then(
          (DocumentSnapshot<Map<String, dynamic>> snapshot) =>
              snapshot.data()?[lastUpdatedAtKey] as int?,
        );

    if (lastUpdatedAt == null) {
      await FirebaseFirestore.instance.collection(usersKey).doc(_uid).update(
        <Object, Object?>{
          lastUpdatedAtKey: DateTime.now().millisecondsSinceEpoch,
        },
      );
      return false;
    }

    return lastFetchedAt == null || lastFetchedAt < lastUpdatedAt;
  }

  ///Upload all local data to FirebaseFirestore if user is the first time user.
  void uploadAll() {
    final List<String> allFav = KanjiBloc.instance.getAllFavKanjis;
    final List<String> allMarked = KanjiBloc.instance.getAllMarkedKanjis;
    final List<KanjiList> allLists = KanjiListBloc.instance.allKanjiLists;

    uploadFavKanjis(allFav);
    uploadMarkedKanjis(allMarked);
    for (final KanjiList list in allLists) {
      uploadKanjiList(list);
    }
  }

  ///Fetch all remote data from FirebaseFirestore if is upgradable.
  Future<void> fetchAll() async {
    final List<String> allFav = await fetchFavKanjis();
    final List<String> allMarked = await fetchMarkedKanjis();
    final List<KanjiList> allLists = await fetchKanjiLists().toList();

    for (final String kanji in allFav) {
      KanjiBloc.instance.addFav(kanji);
    }

    for (final String kanji in allMarked) {
      KanjiBloc.instance.addStar(kanji);
    }

    KanjiListBloc.instance.clearThenAddKanjiLists(allLists);

    SharedPreferencesProvider.instance.lastFetchedAt =
        DateTime.now().millisecondsSinceEpoch;
  }
}

const String usersKey = 'users';
const String favKanjisKey = 'favKanjis';
const String markedKanjisKey = 'markedKanjis';
const String kanjiListsKey = 'kanjiLists';
const String kanjiListUidKey = 'uid';
const String kanjiListNameKey = 'name';
const String kanjiListKanjisKey = 'kanjiStrs';
const String lastUpdatedAtKey = 'lastUpdatedAt';

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/resource/db_provider.dart';
import 'package:kanji_dictionary/resource/jisho_api_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseApiProvider {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  void uploadKanjis(List<Kanji> kanjis, {bool overwrite = false}) {
    debugPrint('Uploading kanjis to Firebase. overwrite is $overwrite');
    for (final Kanji kanji in kanjis) {
      debugPrint('Uploading ${kanji.kanji} to Firebase.');
      uploadKanji(kanji, overwrite: overwrite);
    }
    debugPrint('Uploading completed.');
  }

  Future<void> uploadKanji(Kanji kanji, {bool overwrite = false}) async {
    final DocumentReference<Map<String, dynamic>> docRef = firestore
        .collection('kanjis')
        .doc(kanji.kanji);
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await docRef.get();
    if (!snapshot.exists || overwrite) {
      await docRef.set(<String, dynamic>{
        'grade': kanji.grade,
        'jlpt': kanji.jlpt,
        'kanji': kanji.kanji,
        'frequency': kanji.frequency,
        'onyomi': kanji.onyomi,
        'kunyomi': kanji.kunyomi,
        'strokes': kanji.strokes,
        'parts': kanji.parts,
        'meaning': kanji.meaning,
        'radicals': kanji.radicals,
        'radicalsMeaning': kanji.radicalsMeaning,
        'onyomiWords': kanji.onyomiWords
            .map((Word word) => word.toMap())
            .toList(),
        'kunyomiWords': kanji.kunyomiWords
            .map((Word word) => word.toMap())
            .toList(),
      });
    } else {
      await docRef.update(<Object, Object?>{
        'parts': kanji.parts,
        'onyomiWords': kanji.onyomiWords
            .map((Word word) => word.toMap())
            .toList(),
        'kunyomiWords': kanji.kunyomiWords
            .map((Word word) => word.toMap())
            .toList(),
      });
    }
  }

  @Deprecated('')
  Future<void> completeDatabase() async {
    jishoApiProvider.fetchKanjisByGrade(1).listen((Kanji? kanji) async {
      if (kanji == null) return;
      await fetchAllSentencesFromJishoByKanjis(<String>[kanji.kanji]);
    });
  }

  ///fetch from jisho.org then upload to firestore
  @Deprecated(
    'Use this only for scripting. Do not use this in the released app.',
  )
  Future<void> fetchAllSentencesFromJishoByAllKanjis() async {
    final List<String> kanjiStrs = KanjiBloc.instance.allKanjisList
        .expand(
          (Kanji element) => <String>[
            ...element.kunyomiWords
                .where((Word element) => element.wordText.length > 1)
                .map((Word e) => e.wordText),
            ...element.onyomiWords
                .where((Word element) => element.wordText.length > 1)
                .map((Word e) => e.wordText),
          ],
        )
        .toList();
    // for (var kanji in KanjiBloc.instance.allKanjisList) {
    //   firestore.collection('kanjis').doc(kanji.kanji).update({
    //     'kunyomiWords': kanji.kunyomiWords.map((e) => e.toMap()).toList(),
    //     'onyomiWords': kanji.onyomiWords.map((e) => e.toMap()).toList(),
    //   });
    // }
    //var querySnapshots = await firestore.collection('kanjis').get();
    // for (var snap in querySnapshots.docs) {
    //   var kWords = (snap.data()['kunyomiWords'] as List<dynamic>).map((e) {
    //     debugPrint(e);
    //     return Word.fromMap(e as Map);
    //   });
    //   var oWords = (snap.data()['onyomiWords'] as List<dynamic>)
    //       .map((e) => Word.fromMap(e as Map));
    //
    //   //debugPrint(kWords.map((e) => e['wordText']));
    //
    //   if (kWords.isNotEmpty)
    //     kanjiStrs.addAll(kWords.map((e) => e.wordText).toList());
    //   if (oWords.isNotEmpty)
    //     kanjiStrs.addAll(oWords.map((e) => e.wordText).toList());
    // }

    JishoApiProvider().fetchAllSentencesByKanjis(kanjiStrs);
  }

  ///fetch from Jisho, save to firestore and local database
  static Map<String, List<Sentence>> sentences = <String, List<Sentence>>{};
  Future<void> fetchAllSentencesFromJishoByKanjis(
    List<String> kanjiStrs,
  ) async {
    for (final String kanjiStr in kanjiStrs) {
      JishoApiProvider().fetchAllSentencesByKanji(kanjiStr).listen((
        Sentence? sentence,
      ) async {
        if (sentence != null) {
          debugPrint(sentence.text);
          if (sentences[kanjiStr] == null) {
            sentences[kanjiStr] = <Sentence>[];
            sentences[kanjiStr]!.add(sentence);
          }
        } else {
          if (sentences[kanjiStr] != null && sentences[kanjiStr]!.isNotEmpty) {
            for (final Sentence sen in sentences[kanjiStr]!) {
              await firestore.collection('sentences').doc(kanjiStr).set(
                <String, dynamic>{'dummy': 0},
              );
              await firestore
                  .collection('sentences')
                  .doc(kanjiStr)
                  .collection('sentences')
                  .doc(sen.text)
                  .set(<String, dynamic>{
                    'text': sen.text,
                    'englishText': sen.englishText,
                    'tokens': sen.tokens
                        .map((Token token) => jsonEncode(token.toMap()))
                        .toList(),
                  });
            }
            await DBProvider.db.addSentences(sentences[kanjiStr]!);
          } else {
            if (sentences[kanjiStr] == null) {}
          }
        }
      });
    }
  }

  Stream<Sentence?> fetchAllSentencesFromFirestore() async* {
    final QuerySnapshot<Map<String, dynamic>> kanjiQuerySnapshot =
        await firestore.collection('sentences').get();
    for (final QueryDocumentSnapshot<Map<String, dynamic>> kanjiDoc
        in kanjiQuerySnapshot.docs) {
      final String kanjiStr = kanjiDoc.id;
      final QuerySnapshot<Map<String, dynamic>> sentenceQuerySnapshot =
          await kanjiDoc.reference.collection('sentences').get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> sentenceDoc
          in sentenceQuerySnapshot.docs) {
        final Map<String, dynamic> map = sentenceDoc.data();
        final Sentence sentence = Sentence.fromMap(map)..kanji = kanjiStr;
        yield sentence;
      }
    }
    yield null;
  }

  ///fetch from firestore then save to local database
  Future<void> fetchSentencesByKanjis(List<Kanji> kanjis) async {
    JishoApiProvider()
        .fetchAllSentencesByKanjis(
          kanjis.map((Kanji kanji) => kanji.kanji).toList(),
        )
        .listen((List<dynamic> lis) async {
          final String kanjiStr = lis[0] as String;
          final Sentence sentence = lis[1] as Sentence;
          //debugPrint('I am listening: ${sentence.text}');
          await firestore
              .collection('sentences')
              .doc(kanjiStr)
              .collection('sentences')
              .doc(sentence.text)
              .set(<String, dynamic>{
                'text': sentence.text,
                'englishText': sentence.englishText,
                'tokens': sentence.tokens
                    .map((Token token) => jsonEncode(token.toMap()))
                    .toList(),
              });
          await DBProvider.db.addSentence(sentence);
        });
  }

  ///Used to fetch kanjis that has been loaded to firebase and local db
  Future<void> checkForUpdate(Map<String, Kanji> allLocalKanjis) async {
    final QuerySnapshot<Map<String, dynamic>> querySnapshot = await firestore
        .collection('update')
        .get();
    final List<String> updateKanjis = <String>[];
    for (final String id
        in querySnapshot.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) => doc.id)
            .toList()) {
      if (!allLocalKanjis.containsKey(id) || id == '伺') {
        updateKanjis.add(id);
      }
    }
    if (updateKanjis.isNotEmpty) {
      await fetchAllSentencesFromJishoByKanjis(updateKanjis);
      await downloadKanjis(updateKanjis);
    } else {
      debugPrint('upload is empty');
    }
  }

  ///fetch from Jisho, load to firestore and local database
  Future<void> downloadKanjis(List<String> kanjiStrs) async {
    for (final String kanjiStr in kanjiStrs) {
      final Kanji kanji = await jishoApiProvider.fetchKanjiInfo(kanjiStr);
      await DBProvider.db.addKanji(kanji);
      await uploadKanji(kanji);
    }
  }

  @Deprecated('Used for scripting')
  Future<void> downloadAllKanjis() async {
    final List<Kanji> kanjis = <Kanji>[];
    await firestore.collection('kanjis').get().then((
      QuerySnapshot<Map<String, dynamic>> querySnapshot,
    ) {
      for (final QueryDocumentSnapshot<Map<String, dynamic>> snap
          in querySnapshot.docs) {
        final Kanji kanji = Kanji.fromMap(snap.data());
        debugPrint(kanji.kanji);
        kanjis.add(kanji);
      }
      //DBProvider.db.addAllKanjis(kanjis);
    });
  }

  /// Uploads locally modified readings and words.
  Future<void> uploadUserModifiedKanji(Kanji kanji) async {
    final DocumentSnapshot<Map<String, dynamic>> snap = await firestore
        .collection('userUpdates')
        .doc(kanji.kanji)
        .get();

    if (snap.exists) {
      await firestore.collection('userUpdates').doc(kanji.kanji).update(
        <Object, Object?>{
          'kanji': kanji.kanji,
          'onyomi': FieldValue.arrayUnion(kanji.onyomi),
          'kunyomi': FieldValue.arrayUnion(kanji.kunyomi),
          'onyomiWords': FieldValue.arrayUnion(
            kanji.onyomiWords.map((Word word) => word.toString()).toList(),
          ),
          'kunyomiWords': FieldValue.arrayUnion(
            kanji.kunyomiWords.map((Word word) => word.toString()).toList(),
          ),
        },
      );
    } else {
      await firestore.collection('userUpdates').doc(kanji.kanji).set(
        <String, dynamic>{
          'kanji': kanji.kanji,
          'onyomi': FieldValue.arrayUnion(kanji.onyomi),
          'kunyomi': FieldValue.arrayUnion(kanji.kunyomi),
          'onyomiWords': FieldValue.arrayUnion(
            kanji.onyomiWords.map((Word word) => word.toString()).toList(),
          ),
          'kunyomiWords': FieldValue.arrayUnion(
            kanji.kunyomiWords.map((Word word) => word.toString()).toList(),
          ),
        },
      );
    }
  }

  Future<void> fetchUpdates() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    int? localVersionNum = prefs.getInt(versionKey);

    if (localVersionNum == null) {
      await prefs.setInt(versionKey, 0);
      localVersionNum = 0;
    }

    //To store the kanji that has already been updated
    final List<String> updatedKanjiStrs = <String>[];

    DocumentSnapshot<Map<String, dynamic>> snap = await firestore
        .collection('updates')
        .doc('version')
        .get();
    final int versionNum = snap.data()?['versionNum'] as int? ?? 0;
    if (versionNum > localVersionNum) {
      for (int i = localVersionNum + 1; i <= versionNum; i++) {
        snap = await firestore.collection('updates').doc(i.toString()).get();
        final List<String> kanjis =
            (snap.data()?['kanjis'] as List<dynamic>?)?.cast<String>() ??
            <String>[];
        for (final String kanjiStr in kanjis) {
          if (updatedKanjiStrs.contains(kanjiStr)) continue;
          final Kanji? localKanji = await DBProvider.db.getSingleKanji(
            kanjiStr,
          );
          final Kanji firestoreKanji = Kanji.fromMap(
            (await firestore.collection('kanjis').doc(kanjiStr).get()).data()!,
          );
          localKanji?.kunyomiWords.addAll(firestoreKanji.kunyomiWords);
          localKanji?.onyomiWords.addAll(firestoreKanji.onyomiWords);
          if (localKanji != null) await DBProvider.db.updateKanji(localKanji);
          updatedKanjiStrs.add(kanjiStr);
        }
      }
    }
    return;
  }

  Future<bool> getIsUpdated() async =>
      (await getLocalVersion()) == (await getFirebaseVersion());

  Future<int> getLocalVersion() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? localVersionNum = prefs.getInt(versionKey);
    return localVersionNum ?? 0;
  }

  Future<int> getFirebaseVersion() async =>
      (await firestore.collection('updates').doc('version').get())
              .data()?['versionNum']
          as int? ??
      0;

  void uploadSentence(Sentence sentence, String key) {
    firestore.collection('sentences').doc(key).set(<String, dynamic>{
      'timeStamp': FieldValue.serverTimestamp(),
    });
    firestore
        .collection('sentences')
        .doc(key)
        .collection('sentences')
        .doc(sentence.text)
        .set(<String, dynamic>{
          'englishText': sentence.englishText,
          'text': sentence.text,
          'tokens': sentence.tokens
              .map((Token token) => jsonEncode(token.toMap()))
              .toList(),
        });
  }
}

const String versionKey = 'version';

///for usage in jisho_api_provider
final FirebaseApiProvider firebaseApiProvider = FirebaseApiProvider();

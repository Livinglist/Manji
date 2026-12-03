import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:kanji_dictionary/models/kana.dart';
import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/models/question.dart';
import 'package:kanji_dictionary/models/sentence.dart';
import 'package:kanji_dictionary/resource/constants.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class DBProvider {
  DBProvider._();

  static final DBProvider db = DBProvider._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB({bool needRefresh = false}) async {
    //Initialize database in external storage
    final Directory appDocDir = await getApplicationDocumentsDirectory();
    final String path = join(appDocDir.path, 'dictDB.db');

    if (File(path).existsSync() && needRefresh == false) {
      debugPrint('opening');
      return openDatabase(
        path,
        version: 4,
        onOpen: (Database db) async {
          _database = db;
          debugPrint((await db.query('sqlite_master')).toString());
        },
        onUpgrade: (Database db, int oldVersion, int newVersion) async {
          debugPrint('upgrading');

          if (oldVersion == 1) {
            await db.rawQuery(
              'CREATE TABLE IF NOT EXISTS "IncorrectQuestions" ("id"	'
              'INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "kanjiId"	'
              'INTEGER NOT NULL, "choices"	TEXT NOT NULL, '
              '"selectedIndex"	INTEGER NOT NULL, "rightAnswer"	TEXT NOT '
              'NULL, "questionType" INTEGER NOT NULL DEFAULT 0)',
            );
          }

          if (oldVersion == 2) {
            await db.rawQuery(
              'ALTER TABLE IncorrectQuestions ADD questionType INTEGER '
              'NOT NULL DEFAULT 0',
            );
            await db.rawQuery(
              'ALTER TABLE Kanji ADD studiedTimeStamps TEXT DEFAULT '
              "'[]'",
            );
          }

          if (oldVersion == 3) {
            final String tempPath = join(appDocDir.path, 'temp.db');
            final ByteData data = await rootBundle.load('data/dictDB.db');
            final List<int> bytes = data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            );
            await File(path).writeAsBytes(bytes);
            final Database tempDB = await openDatabase(tempPath);
            final List<Map<String, Object?>> kanjis = await tempDB.query(
              'Kanji',
            );
            await db.delete('Kanji');
            await db.rawQuery('''
CREATE TABLE "Kanji" (
              "id"	INTEGER PRIMARY KEY AUTOINCREMENT,
              "grade"	INTEGER,
              "kanji"	TEXT,
              "strokes"	INTEGER,
              "onyomi"	TEXT,
              "meaning"	TEXT,
              "jlpt"	INTEGER,
              "frequency"	INTEGER,
              "jinmeiyo"	INTEGER,
              "faved"	INTEGER,
              "kunyomi"	TEXT,
              "kunyomiWords"	TEXT,
              "parts"	TEXT,
              "onyomiWords"	TEXT,
              "studiedTimeStamps"	TEXT DEFAULT '[]',
              "radicals"	TEXT DEFAULT '',
              "radicalsMeaning"	TEXT DEFAULT ''
          )''');
            for (final Map<String, Object?> kanji in kanjis) {
              await db.insert('Kanji', kanji);
            }
          }
        },
      );
    } else {
      debugPrint('copying');
      final ByteData data = await rootBundle.load('data/dictDB.db');
      final List<int> bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await File(path).writeAsBytes(bytes);
      return openDatabase(
        path,
        version: 4,
        onOpen: (Database db) async {
          _database = db;
          debugPrint((await db.query('sqlite_master')).toString());
        },
      );
    }
  }

  static List<Kanji> kanjis = <Kanji>[];

  Future<List<Kanji>> getAllKanjis() async {
    final Database db = await database;
    final List<Map<String, Object?>> res = await db.query('Kanji').onError((
      Object error,
      StackTrace stackTrace,
    ) {
      debugPrint('re-initialize');
      return initDB(needRefresh: true)
          .then((Database value) => value.query('Kanji'));
    });

    return res.isNotEmpty
        ? res.map((Map<String, Object?> r) {
            return Kanji.fromDBMap(r);
          }).toList()
        : <Kanji>[];
  }

  @Deprecated(
    'Use this only for scripting. Do not use this in the released app.',
  )
  Future<List<Sentence>> getSentencesByKanji(String kanjiStr) async {
    final Database db = await database;
    final List<Map<String, Object?>> res = await db.rawQuery(
      "SELECT * FROM Sentence WHERE kanji = '$kanjiStr' LIMIT 1",
    );
    final List<Sentence> sentences = await jsonStringToSentences(
      res.single['text']! as String,
    );

    return sentences;
  }

  @Deprecated(
    'Use this only for scripting. Do not use this in the released app.',
  )
  Stream<Sentence> getSentencesByKanjiStream(String kanjiStr) async* {
    final Database db = await database;
    debugPrint((await db.query('sqlite_master')).toString());
    final List<Map<String, Object?>> res = await db.rawQuery(
      "SELECT * FROM Sentence WHERE kanji = '$kanjiStr' LIMIT 1",
    );
    yield* jsonToSentencesStream(res.single['text']! as String);
  }

  Future<String?> getSentencesJsonStringByKanji(String kanjiStr) async {
    final Database db = await database;
    final List<Map<String, Object?>> res = await db.rawQuery(
      "SELECT * FROM Sentence WHERE kanji = '$kanjiStr' LIMIT 1",
    );
    if (res.isNotEmpty) {
      return res.single['text'] as String?;
    } else {
      return null;
    }
  }

  Future<int> addKanji(Kanji kanji) async {
    final Database db = await database;
    final Map<String, dynamic> map = kanji.toDBMap();
    final int raw = await db.insert('Kanji', map);
    return raw;
  }

  ///Used for fetching from Firestore and loading to local database
  Future<int> addSentence(Sentence sentence) async {
    final Database db = await database;
    final Map<String, dynamic> map = sentence.toDBMap();
    final int raw = await db.rawInsert(
      'INSERT Into Sentence (kanji, text) VALUES (?,?)',
      <Object?>[sentence.kanji, map['text']],
    );
    return raw;
  }

  Future<void> addSentences(List<Sentence> sentences) async {
    final Database db = await database;
    await db.rawInsert(
      'INSERT Into Sentence (kanji, text) VALUES (?,?)',
      <Object?>[sentences.first.kanji, sentencesToJson(sentences)],
    );
  }

  Future<void> doScript() async {
    final Database db = await database;

    final Iterable<String> kanjis = (await db.query(
      'Kanji',
      columns: <String>['kanji'],
    )).map((Map<String, Object?> map) => map['kanji']! as String);

    for (final String kanji in kanjis) {
      final List<Map<String, Object?>> q = await db.rawQuery(
        "SELECT * FROM Sentence WHERE kanji = '$kanji'",
      );
      final List<Sentence> sentences = q.map(Sentence.fromDBMap).toList();
      debugPrint(kanji);

      await db.rawDelete("DELETE FROM Sentence WHERE kanji = '$kanji'");
      await db.rawInsert(
        'INSERT Into Sentence (kanji, text) VALUES (?,?)',
        <Object?>[kanji, sentencesToJson(sentences)],
      );
    }
  }

  Future<List<Hiragana>> getAllHiragana() async {
    final Database db = await database;
    final List<Map<String, Object?>> res = await db.query('Hiragana');

    return res.isNotEmpty
        ? res.map((Map<String, Object?> r) {
            return Hiragana.fromMap(r);
          }).toList()
        : <Hiragana>[];
  }

  Future<List<Katakana>> getAllKatakana() async {
    final Database db = await database;
    final List<Map<String, Object?>> res = await db.query('Katakana');

    return res.isNotEmpty
        ? res.map((Map<String, Object?> r) {
            return Katakana.fromMap(r);
          }).toList()
        : <Katakana>[];
  }

  Future<void> updateKanji(Kanji kanji) async {
    final Map<String, dynamic> map = kanji.toDBMap();
    final Database db = await database;

    await db.rawUpdate(
      'UPDATE Kanji SET onyomiWords = ?, onyomi = ?, kunyomiWords = ?, '
      'kunyomi = ? WHERE kanji = ?',
      <Object?>[
        map['onyomiWords'],
        map['onyomi'],
        map['kunyomiWords'],
        map['kunyomi'],
        kanji.kanji,
      ],
    );
  }

  Future<Kanji?> getSingleKanji(String kanjiStr) async {
    final Database db = await database;
    final List<Map<String, Object?>> query = await db.rawQuery(
      "SELECT * FROM Kanji WHERE kanji = '$kanjiStr' LIMIT 1",
    );
    if (query.isEmpty) return null;

    return Kanji.fromDBMap(query.single);
  }

  Future<void> addIncorrectQuestions(List<Question> questions) async {
    final Database db = await database;
    for (final Question q in questions) {
      debugPrint(q.toMap().toString());
      await db.insert('IncorrectQuestions', q.toMap());
    }
    return;
  }

  Future<int> deleteIncorrectQuestion(Question question) async {
    final Database db = await database;
    return db.delete('IncorrectQuestions', where: 'id = ${question.id}');
  }

  Future<List<Question>> getIncorrectQuestions() async {
    final Database db = await database;
    List<Map<String, Object?>> query = await db.query('IncorrectQuestions');

    final List<Question> qs = <Question>[];
    for (Map<String, Object?> i in query) {
      query = await db.query('Kanji', where: 'id = ${i[Keys.kanjiIdKey]}');
      final Kanji kanji = Kanji.fromDBMap(query.single);
      i = Map<String, Object?>.from(i);
      i[Keys.kanjiKey] = kanji;
      qs.add(Question.fromMap(i));
    }

    return qs;
  }

  Future<int> updateKanjiStudiedTimeStamps(Kanji kanji) async {
    final Database db = await database;

    debugPrint(kanji.timeStamps.toString());

    return db.rawUpdate(
      'UPDATE Kanji SET studiedTimeStamps = ? WHERE kanji = ?',
      <Object?>[jsonEncode(kanji.timeStamps), kanji.kanji],
    );
  }
}

Future<bool> getDatabaseStatus() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getBool('databaseStatus') ?? false;
}

Future<void> setDatabaseStatus({required bool dbStatus}) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setBool('databaseStatus', dbStatus);
}

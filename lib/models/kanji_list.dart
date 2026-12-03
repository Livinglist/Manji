import 'dart:convert';

import 'package:uuid/uuid.dart';

class KanjiList {
  KanjiList({required this.name, required this.kanjiStrs})
    : uid = const Uuid().v1();

  KanjiList.from({
    required this.name,
    required this.kanjiStrs,
    required this.uid,
  });

  KanjiList.fromMap(Map<String, dynamic> map)
    : uid = map['uid'] as String? ?? const Uuid().v1(),
      name = map['name'] as String,
      kanjiStrs =
          (map['kanjiStrs'] is String
                  ? jsonDecode(map['kanjiStrs'] as String) as List<dynamic>
                  : map['kanjiStrs'] as List<dynamic>)
              .cast<String>();

  String uid;
  String name;
  List<String> kanjiStrs;

  int get kanjiCount =>
      kanjiStrs.where((String entry) => entry.length == 1).length;

  int get wordCount => kanjiStrs
      .where((String entry) => entry.length > 1)
      .where(
        (String entry) =>
            (jsonDecode(entry) as Map<String, dynamic>).containsKey('meanings'),
      )
      .length;

  int get sentenceCount => kanjiStrs
      .where((String entry) => entry.length > 1)
      .where(
        (String entry) => !(jsonDecode(entry) as Map<String, dynamic>)
            .containsKey('meanings'),
      )
      .length;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'uid': uid,
    'name': name,
    'kanjiStrs': jsonEncode(kanjiStrs),
  };

  @override
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) => other is KanjiList && uid == other.uid;

  @override
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => uid.hashCode;
}

List<KanjiList> kanjiListsFromJsonStr(String? str) {
  if (str == null) return <KanjiList>[];
  return (jsonDecode(str) as List<dynamic>)
      .map((dynamic entry) => KanjiList.fromMap(entry as Map<String, dynamic>))
      .toList();
}

String kanjiListsToJsonStr(List<KanjiList> kanjiLists) =>
    jsonEncode(kanjiLists.map((KanjiList list) => list.toMap()).toList());

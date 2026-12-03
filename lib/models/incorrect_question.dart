import 'package:flutter/foundation.dart' show UniqueKey;
import 'package:kanji_dictionary/models/question.dart';

class IncorrectQuestion extends Question {
  IncorrectQuestion.fromQuestion(super.question)
    : uniqueKey = UniqueKey(),
      super.from();

  IncorrectQuestion.fromMap(super.map)
    : uniqueKey = UniqueKey(),
      super.fromMap();

  final UniqueKey uniqueKey;
}

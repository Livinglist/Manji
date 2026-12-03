import 'package:kanji_dictionary/models/question.dart';

class QuizResult {
  QuizResult({required this.questions});

  final List<Question> questions;
  double get percentage => (totalCorrect / questions.length) * 100;
  int get totalCorrect =>
      questions.where((Question question) => question.isCorrect).length;
  int get totalIncorrect =>
      questions.where((Question question) => !question.isCorrect).length;
  List<Question> get correctQuestions =>
      questions.where((Question question) => question.isCorrect).toList();
  List<Question> get incorrectQuestions =>
      questions.where((Question question) => !question.isCorrect).toList();
}

import 'package:kanji_dictionary/models/kanji.dart';
import 'package:kanji_dictionary/models/question.dart';
import 'package:kanji_dictionary/models/quiz_result.dart';

export 'package:kanji_dictionary/models/question.dart';

class Quiz {
  Quiz({required this.targetedKanjis})
    : questions = targetedKanjis
          .map((Kanji kanji) => Question(targetedKanji: kanji))
          .toList();

  Quiz.from(List<Question> questions)
    : targetedKanjis = questions
          .map((Question question) => question.targetedKanji)
          .toList(),
      questions = questions..shuffle();

  final List<Kanji> targetedKanjis;
  List<Question> questions;
  int _currentQuestionIndex = 0;

  int get questionsCount => questions.length;
  Question get currentQuestion => questions[_currentQuestionIndex];

  /// Submits the user's answer to the current question.
  bool submitAnswer(int selected) {
    questions[_currentQuestionIndex].selected = selected;
    ++_currentQuestionIndex;
    return _currentQuestionIndex < questions.length;
  }

  QuizResult getQuizResult() => QuizResult(questions: questions);
  Question operator [](int index) => questions[index];
}

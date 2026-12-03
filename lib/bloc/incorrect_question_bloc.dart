import 'package:kanji_dictionary/resource/repository.dart';
import 'package:rxdart/rxdart.dart';

export 'package:kanji_dictionary/models/question.dart';

class IqBloc {
  final BehaviorSubject<List<Question>> _iqFetcher =
      BehaviorSubject<List<Question>>();

  List<Question> _qs = <Question>[];
  Stream<List<Question>> get incorrectQuestions => _iqFetcher.stream;

  List<Kanji> get kanjisContainedInQuiz =>
      _qs.map((Question q) => q.targetedKanji).toList();

  void getAllIncorrectQuestions() {
    repo.getIncorrectQuestions().then((List<Question> qs) {
      _qs = qs;
      _iqFetcher.sink.add(_qs);
    });
  }

  void addIncorrectQuestions(List<Question> questions) {
    repo.addIncorrectQuestions(questions).whenComplete(() {
      _qs.addAll(questions);
      _iqFetcher.sink.add(_qs);
    });
  }

  void deleteIncorrectQuestion(Question question) {
    repo.deleteIncorrectQuestion(question).whenComplete(() {
      _qs.remove(question);
      _iqFetcher.sink.add(_qs);
    });
  }

  void deleteAllIncorrectQuestions() {
    for (final Question q in _qs) {
      repo.deleteIncorrectQuestion(q);
    }
    _qs.clear();
    _iqFetcher.sink.add(_qs);
  }

  void dispose() {
    _iqFetcher.close();
  }
}

final IqBloc iqBloc = IqBloc();

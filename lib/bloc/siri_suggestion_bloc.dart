import 'package:rxdart/rxdart.dart';

class SiriSuggestionBloc {
  SiriSuggestionBloc._();

  final BehaviorSubject<String> _siriSuggestionFetcher =
      BehaviorSubject<String>();

  static final SiriSuggestionBloc instance = SiriSuggestionBloc._();

  Stream<String> get siriSuggestion => _siriSuggestionFetcher.stream;

  void suggest(String kanjiStr) {
    _siriSuggestionFetcher.sink.add(kanjiStr);
  }

  void dispose() {
    _siriSuggestionFetcher.close();
  }
}

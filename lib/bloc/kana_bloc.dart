import 'package:kanji_dictionary/resource/repository.dart';
import 'package:rxdart/rxdart.dart';

export 'package:kanji_dictionary/models/kana.dart';

class KanaBloc {
  final BehaviorSubject<List<Hiragana>> _hiraganaFetcher =
      BehaviorSubject<List<Hiragana>>();
  final BehaviorSubject<List<Katakana>> _katakanaFetcher =
      BehaviorSubject<List<Katakana>>();

  Stream<List<Hiragana>> get hiragana => _hiraganaFetcher.stream;
  Stream<List<Katakana>> get katakana => _katakanaFetcher.stream;

  void init() {
    repo.getAllKatakana().then((List<Katakana> katakanas) {
      if (!_katakanaFetcher.isClosed) _katakanaFetcher.sink.add(katakanas);
    });
    repo.getAllHiragana().then((List<Hiragana> hiraganas) {
      if (!_hiraganaFetcher.isClosed) _hiraganaFetcher.sink.add(hiraganas);
    });
  }

  void dispose() {
    _hiraganaFetcher.close();
    _katakanaFetcher.close();
  }
}

final KanaBloc kanaBloc = KanaBloc();

import 'package:kanji_dictionary/resource/google_api_provider.dart';
import 'package:rxdart/rxdart.dart';

class TextRecognizeBloc {
  TextRecognizeBloc({Future<String> Function(String)? extractText})
    : _extractText = extractText ?? GoogleApiProvider.extractTextFromImage;

  final PublishSubject<String?> _textFetcher = PublishSubject<String?>();
  final Future<String> Function(String) _extractText;

  Stream<String?> get text => _textFetcher.stream;

  Future<void> extractTextFromImage(String imgStr) async {
    if (_textFetcher.isClosed) return;
    _textFetcher.add(null);
    try {
      final String text = await _extractText(imgStr);
      if (!_textFetcher.isClosed) _textFetcher.add(text);
    } on Object catch (error, stackTrace) {
      if (!_textFetcher.isClosed) _textFetcher.addError(error, stackTrace);
    }
  }

  void reset() => _textFetcher.drain<void>();

  void dispose() {
    _textFetcher.close();
  }
}

final TextRecognizeBloc textRecognizeBloc = TextRecognizeBloc();

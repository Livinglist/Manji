import 'package:kanji_dictionary/bloc/kanji_bloc.dart';
import 'package:kanji_dictionary/ui/kanji_recognize_page/resource/brain.dart';
import 'package:rxdart/rxdart.dart';

class KanjiRecognitionBloc {
  KanjiRecognitionBloc({AppBrain? brain}) : _brain = brain ?? AppBrain();

  final PublishSubject<List<Kanji>> _predictedKanjiFetcher =
      PublishSubject<List<Kanji>>();
  final AppBrain _brain;

  Stream<List<Kanji>> get predictedKanji => _predictedKanjiFetcher.stream;

  Future<void> predict(List<Offset?> points, double canvasSize) async {
    try {
      final List<Map<String, Object?>> predictions = await _brain
          .processCanvasPoints(List<Offset?>.of(points), canvasSize);
      final List<Kanji> kanjis = predictions
          .map(
            (Map<String, Object?> prediction) =>
                KanjiBloc.instance.allKanjisMap[prediction['label']],
          )
          .whereType<Kanji>()
          .toList();
      if (!_predictedKanjiFetcher.isClosed) {
        _predictedKanjiFetcher.add(kanjis);
      }
    } on Object catch (error, stackTrace) {
      if (!_predictedKanjiFetcher.isClosed) {
        _predictedKanjiFetcher.addError(error, stackTrace);
      }
    }
  }

  void dispose() {
    _predictedKanjiFetcher.close();
  }
}

final KanjiRecognitionBloc kanjiRecognizeBloc = KanjiRecognitionBloc();

import 'package:flutter_test/flutter_test.dart';
import 'package:kanji_dictionary/bloc/kanji_recognition_bloc.dart';
import 'package:kanji_dictionary/bloc/text_recognize_bloc.dart';
import 'package:kanji_dictionary/ui/kanji_recognize_page/resource/brain.dart';

class FailingBrain extends AppBrain {
  @override
  Future<List<Map<String, Object?>>> processCanvasPoints(
    List<Offset?> points,
    double canvasSize,
  ) async => throw StateError('Model unavailable');
}

void main() {
  test('handwriting initialization failures reach the result stream', () async {
    final KanjiRecognitionBloc bloc = KanjiRecognitionBloc(
      brain: FailingBrain(),
    );
    addTearDown(bloc.dispose);
    final Future<void> expectation = expectLater(
      bloc.predictedKanji,
      emitsError(isA<StateError>()),
    );

    await bloc.predict(<Offset?>[Offset.zero, null], 100);
    await expectation;
  });

  test('OCR failures finish loading and allow a successful retry', () async {
    bool fail = true;
    final TextRecognizeBloc bloc = TextRecognizeBloc(
      extractText: (String image) async {
        if (fail) throw StateError('Service unavailable');
        return '一';
      },
    );
    addTearDown(bloc.dispose);
    final Future<void> expectation = expectLater(
      bloc.text,
      emitsInOrder(<Object?>[null, emitsError(isA<StateError>()), null, '一']),
    );

    await bloc.extractTextFromImage('first');
    fail = false;
    await bloc.extractTextFromImage('retry');
    await expectation;
  });
}

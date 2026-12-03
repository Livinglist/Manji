import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as im;
import 'package:kanji_dictionary/ui/kanji_recognize_page/resource/brain.dart';

void main() {
  test('handwriting pixels retain the original model normalization', () {
    final im.Image image = im.Image(width: 2, height: 2)
      ..setPixelRgb(0, 0, 0, 0, 0)
      ..setPixelRgb(1, 0, 255, 255, 255)
      ..setPixelRgb(0, 1, 255, 0, 0)
      ..setPixelRgb(1, 1, 0, 255, 0);
    final Float32List values = Float32List.view(
      AppBrain().imageToByteListFloat32(image, 2).buffer,
    );
    expect(values[0], 0);
    expect(values[1], closeTo(1.01, 0.0001));
    expect(values[2], closeTo(0.299, 0.0001));
    expect(values[3], closeTo(0.597, 0.0001));
  });

  test('predictions return the ten strongest matching kanji labels', () {
    final List<double> scores = List<double>.generate(12, (int i) => i / 12);
    final List<String> labels = List<String>.generate(12, (int i) => '$i\r');
    final List<Map<String, Object?>> results = AppBrain.rankPredictions(
      scores,
      labels,
    );
    expect(results, hasLength(10));
    expect(results.first['label'], '11');
    expect(results.last['label'], '2');
    expect(results.first['confidence'], scores.last);
    expect(
      () => AppBrain.rankPredictions(scores, <String>[]),
      throwsStateError,
    );
  });
}

import 'dart:typed_data';
import 'dart:ui' as ui show Image;
import 'dart:ui' hide Image;

import 'package:flutter/services.dart';
import 'package:image/image.dart' as im;
import 'package:kanji_dictionary/ui/kanji_recognize_page/resource/constants.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

export 'package:material_ui/material_ui.dart' show Offset;

final Paint kBackgroundPaint = Paint()..color = kBrushBlack;

class AppBrain {
  Future<void>? _loading;
  late Interpreter _interpreter;
  List<String> _labels = <String>[];

  Future<void> loadModel() =>
      _loading ??= _loadModel().onError((Object error, StackTrace stackTrace) {
        _loading = null;
        Error.throwWithStackTrace(error, stackTrace);
      });

  Future<void> _loadModel() async {
    _interpreter = await Interpreter.fromAsset('data/model.tflite');
    _labels = (await rootBundle.loadString('data/labels.txt'))
        .trim()
        .split('\n');
  }

  Future<List<Map<String, Object?>>> processCanvasPoints(
    List<Offset?> points,
    double canvasSize,
  ) async {
    await loadModel();
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, canvasSize, canvasSize),
    )..drawRect(Rect.fromLTWH(0, 0, canvasSize, canvasSize), kBackgroundPaint);
    for (int i = 0; i < points.length - 1; i++) {
      final Offset? start = points[i];
      final Offset? end = points[i + 1];
      if (start != null && end != null) {
        canvas.drawLine(start, end, kWhitePaint);
      }
    }
    final Picture picture = recorder.endRecording();
    final ui.Image raster = await picture.toImage(
      canvasSize.toInt(),
      canvasSize.toInt(),
    );
    final ByteData? bytes = await raster.toByteData(
      format: ImageByteFormat.png,
    );
    raster.dispose();
    picture.dispose();
    if (bytes == null) throw StateError('Could not render handwriting.');
    final im.Image image = im.copyResize(
      im.decodeImage(bytes.buffer.asUint8List())!,
      width: kModelInputSize,
      height: kModelInputSize,
    );
    return predictImage(image);
  }

  Future<List<Map<String, Object?>>> predictImage(im.Image image) async {
    await loadModel();
    final Interpreter interpreter = _interpreter;
    final Float32List pixels = Float32List.view(
      imageToByteListFloat32(image, kModelInputSize).buffer,
    );
    final List<int> inputShape = interpreter.getInputTensor(0).shape;
    final List<int> outputShape = interpreter.getOutputTensor(0).shape;
    final int outputSize = outputShape.reduce((int a, int b) => a * b);
    final List<double> output = List<double>.filled(outputSize, 0);
    final Object outputTensor = output.reshape<double>(outputShape);
    interpreter.run(pixels.reshape<double>(inputShape), outputTensor);
    final List<double> scores = (outputTensor as List<dynamic>)
        .expand<dynamic>((dynamic row) => row as List<dynamic>)
        .cast<double>()
        .toList();
    return rankPredictions(scores, _labels);
  }

  /// Preserves the original model's grayscale normalization and weights.
  Uint8List imageToByteListFloat32(im.Image image, int inputSize) {
    final Float32List pixels = Float32List(inputSize * inputSize);
    int index = 0;
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final im.Pixel pixel = image.getPixel(x, y);
        pixels[index++] =
            (0.299 * pixel.r + 0.597 * pixel.g + 0.114 * pixel.b) / 255;
      }
    }
    return pixels.buffer.asUint8List();
  }

  static List<Map<String, Object?>> rankPredictions(
    List<double> scores,
    List<String> labels,
  ) {
    if (scores.length != labels.length) {
      throw StateError('Model output and label count do not match.');
    }
    final List<int> indices = List<int>.generate(scores.length, (int i) => i)
      ..sort((int a, int b) => scores[b].compareTo(scores[a]));
    return indices
        .take(10)
        .map(
          (int i) => <String, Object?>{
            'index': i,
            'label': labels[i].trim(),
            'confidence': scores[i],
          },
        )
        .toList();
  }
}

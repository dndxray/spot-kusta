import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class MlResult {
  final String label;
  final double confidence;
  final String riskLevel;

  const MlResult({
    required this.label,
    required this.confidence,
    required this.riskLevel,
  });

  double get confidencePercent => confidence * 100;
}

class TfliteMlService {
  static const String _modelPath = "assets/models/model.tflite";

  static const int _inputSize = 224;
  static const List<String> _classNames = [
  "bukan_kulit",
  "bukan_kusta",
  "kusta",
];

static const int _kustaIndex = 2;
  Interpreter? _interpreter;

  Future<void> loadModel() async {
    if (_interpreter != null) return;

    final options = InterpreterOptions()
      ..threads = 2;

    _interpreter = await Interpreter.fromAsset(
      _modelPath,
      options: options,
    );

    print("========== MODEL INFO ==========");
    print("Input Shape : ${_interpreter!.getInputTensor(0).shape}");
    print("Output Shape: ${_interpreter!.getOutputTensor(0).shape}");
    print("===============================");
  }

  Future<MlResult> predictImageFile(File imageFile) async {
    await loadModel();
    final bytes = await imageFile.readAsBytes();
    final decodedImage = img.decodeImage(bytes);
    if (decodedImage == null) {
      throw Exception("Gagal membaca gambar.");
    }

    final resized = img.copyResize(
      decodedImage,
      width: _inputSize,
      height: _inputSize,
    );

    final input = List.generate(
      1,
      (_) => List.generate(
        _inputSize,
        (y) => List.generate(
          _inputSize,
          (x) {
            final pixel = resized.getPixel(x, y);

            return <double>[
              pixel.r / 255.0,
              pixel.g / 255.0,
              pixel.b / 255.0,
            ];
          },
        ),
      ),
    );

    final output = List.generate(
      1,
      (_) => List.filled(3, 0.0),
    );

    try {
      print("Sebelum Run");

      _interpreter!.run(input, output);

      print("Sesudah Run");
      print("Raw output: ${output[0]}");
    } catch (e, s) {
      print("============== ERROR ==============");
      print(e);
      print(s);
      print("===================================");
      rethrow;
    }

    final probs = (output[0] as List)
    .map((e) => (e as num).toDouble())
    .toList();

    int predictedIndex = 0;

    for (int i = 1; i < probs.length; i++) {
      if (probs[i] > probs[predictedIndex]) {
        predictedIndex = i;
      }
    }

final predictedLabel = _classNames[predictedIndex];

if (predictedLabel == "bukan_kulit") {
  return MlResult(
    label: "bukan_kulit",
    confidence: probs[0],
    riskLevel: "Tidak Valid",
  );
  }

  final kustaConfidence = probs[2];
  final confidencePercent = kustaConfidence * 100;

  String riskLevel;

  if (confidencePercent < 30) {
    riskLevel = "Rendah";
  } else if (confidencePercent < 70) {
    riskLevel = "Sedang";
  } else {
    riskLevel = "Tinggi";
  }

  return MlResult(
  label: predictedLabel,
  confidence: kustaConfidence,
  riskLevel: riskLevel,
  );
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
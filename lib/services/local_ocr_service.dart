import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';

/// On-device OCR service using Google ML Kit.
///
/// Contract:
/// - Input: image bytes (jpg/png)
/// - Output: recognized raw text
/// - No network calls
class LocalOcrService {
  LocalOcrService({TextRecognitionScript script = TextRecognitionScript.latin})
      : _recognizer = TextRecognizer(script: script);

  final TextRecognizer _recognizer;

  bool get isSupportedPlatform {
    // ML Kit plugin supports Android/iOS only.
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  Future<String> extractText(Uint8List imageBytes) async {
    if (!isSupportedPlatform) {
      throw UnsupportedError(
        'On-device OCR is only supported on Android/iOS. Current platform: $defaultTargetPlatform',
      );
    }

    final file = await _writeTempImage(imageBytes);
    try {
      final inputImage = InputImage.fromFilePath(file.path);
      final recognizedText = await _recognizer.processImage(inputImage);
      return recognizedText.text;
    } on MissingPluginException {
      // Happens if the app wasn't fully rebuilt after adding the plugin,
      // or if running on an unsupported target.
      throw StateError(
        'OCR plugin not available. Do a full restart (flutter clean + flutter run) and ensure you are running on Android/iOS.',
      );
    }
  }

  Future<File> _writeTempImage(Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/ocr_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    return file.writeAsBytes(bytes, flush: true);
  }

  Future<void> dispose() async {
    await _recognizer.close();
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Reads the lines of text in a photo, on the phone (works with no signal).
class LabelReader {
  const LabelReader();

  Future<List<String>> read(String path) async {
    final recognizer = TextRecognizer();
    try {
      final text = await recognizer.processImage(InputImage.fromFilePath(path));
      return [for (final b in text.blocks) for (final l in b.lines) l.text];
    } finally {
      await recognizer.close();
    }
  }
}

final labelReaderProvider = Provider((ref) => const LabelReader());

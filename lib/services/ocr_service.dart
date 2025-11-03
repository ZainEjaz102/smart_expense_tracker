import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OCRService {
  final textRecognizer = TextRecognizer();

  Future<String> extractText(File image) async {
    final input = InputImage.fromFile(image);
    final result = await textRecognizer.processImage(input);
    return result.text;
  }
}
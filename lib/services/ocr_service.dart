import 'package:google_ml_kit/google_ml_kit.dart';
import 'dart:io';

class OCRService {
  Future<String> extractText(File image) async {
    final inputImage = InputImage.fromFile(image);
    final textDetector = GoogleMlKit.vision.textRecognizer();
    final RecognizedText recognizedText = await textDetector.processImage(inputImage);
    await textDetector.close();
    return recognizedText.text;
  }
}
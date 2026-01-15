import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OCRService {
  static Future<String> extractText(File image) async {
    final recognizer = TextRecognizer();
    final inputImage = InputImage.fromFile(image);

    final result = await recognizer.processImage(inputImage);
    await recognizer.close();

    return result.text;
  }
}

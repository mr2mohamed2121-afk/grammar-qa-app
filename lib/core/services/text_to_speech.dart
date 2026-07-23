import 'package:injectable/injectable.dart';

class FlutterTts {
  Future<List<dynamic>> get getLanguages async => <dynamic>[];
  Future<List<dynamic>> get getVoices async => <dynamic>[];
  Future<bool> get isSpeaking async => false;
  Future<bool?> isLanguageAvailable(String language) async => false;
  Future<void> pause() async {}
  void setCompletionHandler(void Function() handler) {}
  void setErrorHandler(void Function(String msg) handler) {}
  Future<void> setLanguage(String language) async {}
  Future<void> setPitch(double pitch) async {}
  Future<void> setSpeechRate(double rate) async {}
  Future<void> setVoice(Map<String, String> voice) async {}
  Future<void> setVolume(double volume) async {}
  Future<void> speak(String text) async {}
  Future<void> stop() async {}
}

@lazySingleton
class TextToSpeechService {
  TextToSpeechService(this._flutterTts) {
    _initializeTts();
  }
  final FlutterTts _flutterTts;
  bool _isInitialized = false;

  Future<List<dynamic>> getLanguages() async => _flutterTts.getLanguages;

  Future<List<dynamic>> getVoices() async => _flutterTts.getVoices;

  Future<bool> isLanguageAvailable(String language) async => await _flutterTts.isLanguageAvailable(language) ?? false;

  Future<bool> isSpeaking() async => _flutterTts.isSpeaking;

  Future<void> pause() async {
    await _flutterTts.pause();
  }

  Future<void> setLanguage(String language) async {
    await _flutterTts.setLanguage(language);
  }

  Future<void> setPitch(double pitch) async {
    await _flutterTts.setPitch(pitch);
  }

  Future<void> setSpeechRate(double rate) async {
    await _flutterTts.setSpeechRate(rate);
  }

  Future<void> setVoice(Map<String, String> voice) async {
    await _flutterTts.setVoice(voice);
  }

  Future<void> setVolume(double volume) async {
    await _flutterTts.setVolume(volume);
  }

  Future<void> speak(String text) async {
    if (!_isInitialized) await _initializeTts();
    await _flutterTts.speak(text);
  }

  // Speak feedback
  Future<void> speakFeedback(bool isCorrect, String explanation) async {
    if (isCorrect) {
      await speak('إجابة صحيحة! $explanation');
    } else {
      await speak('إجابة خاطئة. $explanation');
    }
  }

  // Speak question with options
  Future<void> speakQuestion(String question, List<String> options) async {
    var fullText = '$question. ';
    for (var i = 0; i < options.length; i++) {
      fullText += 'الخيار ${i + 1}: ${options[i]}. ';
    }
    await speak(fullText);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }

  Future<void> _initializeTts() async {
    await _flutterTts.setLanguage('ar-SA'); // Arabic (Saudi Arabia)
    await _flutterTts.setSpeechRate(0.5); // Slower for learning
    await _flutterTts.setVolume(1);
    await _flutterTts.setPitch(1);

    _flutterTts.setCompletionHandler(() {
      // TTS completed successfully
    });

    _flutterTts.setErrorHandler((msg) {
      // Handle TTS error: $msg
    });

    _isInitialized = true;
  }
}

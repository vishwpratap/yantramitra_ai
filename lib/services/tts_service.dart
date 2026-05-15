import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    await _flutterTts.setSharedInstance(true);
    await _flutterTts.awaitSpeakCompletion(true);
    _isInitialized = true;
  }

  Future<void> speak(String text, String language) async {
    await initialize();
    
    if (language == 'mr') {
      await _flutterTts.setLanguage('hi-IN'); // Use Hindi for Marathi as fallback
    } else {
      await _flutterTts.setLanguage('en-US');
    }
    
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }

  Future<void> setVolume(double volume) async {
    await _flutterTts.setVolume(volume);
  }
}

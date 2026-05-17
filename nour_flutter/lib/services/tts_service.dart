import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final FlutterTts _tts = FlutterTts();

  static bool _isSpeaking = false;

  static bool get isSpeaking => _isSpeaking;

  static Future speak(String text) async {
    if (_isSpeaking) {
      await stop();
      return;
    }

    await _tts.setLanguage("ar");
    await _tts.setSpeechRate(0.4);
    await _tts.setPitch(1.0);

    _isSpeaking = true;

    _tts.setCompletionHandler(() {
      _isSpeaking = false;
    });

    await _tts.speak(text);
  }

  static Future stop() async {
    await _tts.stop();
    _isSpeaking = false;
  }
}
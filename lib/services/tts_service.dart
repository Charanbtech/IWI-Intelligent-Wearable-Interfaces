import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  final FlutterTts _tts = FlutterTts();
  bool _isEnabled = true;
  String _language = "en-US";

  Future<void> init() async {
    await _tts.setLanguage(_language);
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
  }

  void setEnabled(bool enabled) {
    _isEnabled = enabled;
  }

  void setLanguage(String lang) async {
    _language = lang;
    await _tts.setLanguage(lang);
  }

  Future<void> speak(String text) async {
    if (!_isEnabled || text.isEmpty) return;
    await _tts.speak(text);
  }
}

import 'package:flutter_tts/flutter_tts.dart';
import 'package:vovofacil/app_config.dart';
import 'package:vovofacil/services/speaker.dart';

class TtsSpeaker implements Speaker {
  FlutterTts? _tts;

  Future<void> init() async {
    final tts = FlutterTts();
    try {
      await tts.setLanguage(AppConfig.ttsLanguage);
      await tts.setSpeechRate(0.42);
      await tts.setVolume(1);
      await tts.setPitch(1);
      await tts.awaitSpeakCompletion(false);
    } catch (_) {
      // The screen still works if this device has no Portuguese voice.
    }
    _tts = tts;
  }

  @override
  Future<void> speak(String text) async {
    final tts = _tts;
    final spoken = text.trim();
    if (tts == null || spoken.isEmpty) return;
    try {
      await tts.stop();
      await tts.speak(spoken);
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}

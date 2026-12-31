import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Browser-supported Web Speech API (`window.speechSynthesis`) service.
class SpeechService {
  bool get isSupported => true;

  List<String> getVoices() {
    try {
      final list = web.window.speechSynthesis.getVoices().toDart;
      if (list.isEmpty) return const ['Default Browser Voice'];
      return list.map((v) => v.name).where((n) => n.isNotEmpty).toList();
    } catch (_) {
      return const ['Default Browser Voice'];
    }
  }

  void speak(
    String text, {
    String? voiceName,
    double pitch = 1.0,
    double rate = 1.0,
    double volume = 1.0,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    try {
      final synth = web.window.speechSynthesis;
      synth.cancel();
      final utterance = web.SpeechSynthesisUtterance(trimmed);
      utterance.pitch = pitch.clamp(0.5, 2.0);
      utterance.rate = rate.clamp(0.5, 2.0);
      utterance.volume = volume.clamp(0.0, 1.0);
      if (voiceName != null && voiceName.isNotEmpty) {
        final voices = synth.getVoices().toDart;
        for (final v in voices) {
          if (v.name == voiceName) {
            utterance.voice = v;
            break;
          }
        }
      }
      synth.speak(utterance);
    } catch (_) {
      // Ignore if browser blocks autoplay speech before user gesture.
    }
  }

  void stop() {
    try {
      web.window.speechSynthesis.cancel();
    } catch (_) {
      // No-op.
    }
  }
}

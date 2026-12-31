/// Fallback no-op speech synthesis service for non-web targets and VM tests.
class SpeechService {
  bool get isSupported => false;

  List<String> getVoices() => const ['Default System Voice'];

  void speak(
    String text, {
    String? voiceName,
    double pitch = 1.0,
    double rate = 1.0,
    double volume = 1.0,
  }) {}

  void stop() {}
}

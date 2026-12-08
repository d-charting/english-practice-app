import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'models.dart';

/// Plays lesson sentences with the device's neural voices.
///
/// The MVP uses on-device TTS so it works offline with no content backend.
/// Pre-generated cloud TTS and real recordings can replace this behind the
/// same interface later.
class SpeechPlayer {
  SpeechPlayer([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _tts.awaitSpeakCompletion(true);
    _ready = true;
  }

  /// [speed] is relative: 1.0 = normal speaking rate.
  Future<void> speak(String text,
      {required Accent accent, double speed = 1.0}) async {
    await _init();
    await _tts.stop();
    await _tts.setLanguage(accent.locale);
    // flutter_tts treats 0.5 as the normal rate on both Android and iOS.
    await _tts.setSpeechRate((0.5 * speed).clamp(0.1, 1.0));
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}

final speechPlayerProvider = Provider((ref) => SpeechPlayer());

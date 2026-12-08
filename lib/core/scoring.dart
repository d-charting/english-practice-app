import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'models.dart';
import 'word_diff.dart';

class WordScore {
  const WordScore(this.word, this.score, {this.errorType});
  final String word;

  /// 0..100.
  final double score;

  /// Azure's error type: None, Omission, Insertion, Mispronunciation...
  final String? errorType;
}

class PronunciationResult {
  const PronunciationResult({
    required this.overall,
    required this.words,
    this.accuracy,
    this.fluency,
    this.completeness,
    this.prosody,
    this.recognized,
  });

  final double overall;
  final double? accuracy;
  final double? fluency;
  final double? completeness;
  final double? prosody;
  final List<WordScore> words;
  final String? recognized;

  List<String> get weakWords =>
      words.where((w) => w.score < 60).map((w) => w.word).toList();
}

/// Turns an on-device transcript into a word-match score. No phoneme
/// detail, but free and works without a key.
PronunciationResult scoreFromTranscript(String reference, String heard) {
  final diff = diffWords(reference, heard);
  final words = diff.tokens
      .where((t) => t.expected != null)
      .map((t) => WordScore(t.expected!,
          t.status == TokenStatus.correct ? 100 : 0,
          errorType: t.status == TokenStatus.correct ? 'None' : 'Omission'))
      .toList();
  return PronunciationResult(
    overall: diff.score.toDouble(),
    completeness: diff.score.toDouble(),
    words: words,
    recognized: heard,
  );
}

/// Parses an Azure short-audio REST response with pronunciation assessment.
/// Scores sit either directly on NBest[0] or under "PronunciationAssessment",
/// depending on API version, so both are read.
PronunciationResult parseAzureResponse(Map<String, dynamic> json) {
  final nbest = (json['NBest'] as List?)?.cast<Map<String, dynamic>>();
  if (nbest == null || nbest.isEmpty) {
    throw const ScoringException('No speech recognised. Try again.');
  }
  final best = nbest.first;
  final pa = (best['PronunciationAssessment'] as Map<String, dynamic>?) ?? best;
  double? num_(Map<String, dynamic> m, String k) => (m[k] as num?)?.toDouble();

  final words = ((best['Words'] as List?) ?? const []).map((w) {
    final m = w as Map<String, dynamic>;
    final wpa = (m['PronunciationAssessment'] as Map<String, dynamic>?) ?? m;
    return WordScore(
      m['Word'] as String,
      num_(wpa, 'AccuracyScore') ?? 0,
      errorType: wpa['ErrorType'] as String?,
    );
  }).toList();

  return PronunciationResult(
    overall: num_(pa, 'PronScore') ?? num_(pa, 'AccuracyScore') ?? 0,
    accuracy: num_(pa, 'AccuracyScore'),
    fluency: num_(pa, 'FluencyScore'),
    completeness: num_(pa, 'CompletenessScore'),
    prosody: num_(pa, 'ProsodyScore'),
    words: words,
    recognized: best['Display'] as String? ?? json['DisplayText'] as String?,
  );
}

class ScoringException implements Exception {
  const ScoringException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Azure AI Speech pronunciation assessment over the short-audio REST API.
///
/// For development the key comes from --dart-define. Before release this
/// must switch to short-lived tokens minted by a backend so no key ships
/// inside the app.
class AzurePronunciationScorer {
  AzurePronunciationScorer({
    String? key,
    String? region,
    http.Client? client,
  })  : _key = key ?? const String.fromEnvironment('AZURE_SPEECH_KEY'),
        _region = region ??
            const String.fromEnvironment('AZURE_SPEECH_REGION',
                defaultValue: 'southeastasia'),
        _client = client ?? http.Client();

  final String _key;
  final String _region;
  final http.Client _client;

  bool get isConfigured => _key.isNotEmpty;

  Future<PronunciationResult> score({
    required File wav,
    required String referenceText,
    required Accent accent,
  }) async {
    final config = base64Encode(utf8.encode(jsonEncode({
      'ReferenceText': referenceText,
      'GradingSystem': 'HundredMark',
      'Granularity': 'Word',
      'Dimension': 'Comprehensive',
      'EnableMiscue': true,
      'EnableProsodyAssessment': true,
    })));
    final uri = Uri.https(
      '$_region.stt.speech.microsoft.com',
      '/speech/recognition/conversation/cognitiveservices/v1',
      {'language': accent.locale, 'format': 'detailed'},
    );
    final res = await _client.post(
      uri,
      headers: {
        'Ocp-Apim-Subscription-Key': _key,
        'Content-Type': 'audio/wav; codecs=audio/pcm; samplerate=16000',
        'Accept': 'application/json',
        'Pronunciation-Assessment': config,
      },
      body: await wav.readAsBytes(),
    );
    if (res.statusCode != 200) {
      throw ScoringException('Scoring failed (${res.statusCode}).');
    }
    return parseAzureResponse(jsonDecode(res.body) as Map<String, dynamic>);
  }
}

final azureScorerProvider = Provider((ref) => AzurePronunciationScorer());

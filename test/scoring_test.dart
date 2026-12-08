import 'package:english_practice/core/scoring.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses Azure response with flat scores', () {
    final r = parseAzureResponse({
      'RecognitionStatus': 'Success',
      'NBest': [
        {
          'Display': 'Nice to meet you.',
          'AccuracyScore': 90.0,
          'FluencyScore': 80.0,
          'CompletenessScore': 100.0,
          'PronScore': 88.5,
          'Words': [
            {'Word': 'nice', 'AccuracyScore': 95.0, 'ErrorType': 'None'},
            {'Word': 'meet', 'AccuracyScore': 40.0, 'ErrorType': 'Mispronunciation'},
          ],
        }
      ],
    });
    expect(r.overall, 88.5);
    expect(r.fluency, 80);
    expect(r.words.length, 2);
    expect(r.weakWords, ['meet']);
    expect(r.recognized, 'Nice to meet you.');
  });

  test('parses Azure response with nested PronunciationAssessment', () {
    final r = parseAzureResponse({
      'NBest': [
        {
          'PronunciationAssessment': {
            'AccuracyScore': 70.0,
            'PronScore': 72.0,
            'ProsodyScore': 65.0,
          },
          'Words': [
            {
              'Word': 'hello',
              'PronunciationAssessment': {'AccuracyScore': 70.0, 'ErrorType': 'None'}
            },
          ],
        }
      ],
    });
    expect(r.overall, 72);
    expect(r.prosody, 65);
    expect(r.words.single.score, 70);
  });

  test('throws when nothing was recognised', () {
    expect(() => parseAzureResponse({'RecognitionStatus': 'NoMatch'}),
        throwsA(isA<ScoringException>()));
  });

  test('device transcript scoring marks missed words', () {
    final r = scoreFromTranscript('I come home at six.', 'I come home six');
    expect(r.overall, 80);
    expect(r.weakWords, ['at']);
  });
}

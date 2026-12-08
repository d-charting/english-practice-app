import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/models.dart';
import '../../core/progress.dart';
import '../../core/scoring.dart';
import '../../core/settings.dart';
import '../../core/strings.dart';
import '../../core/tts.dart';
import '../common/practice_widgets.dart';

enum _Phase { idle, capturing, scoring, result }

/// Listen, repeat aloud, get scored.
///
/// With an Azure key the app records a WAV file, plays it back next to the
/// original and asks Azure for word-level pronunciation scores. Without a
/// key it falls back to the device's speech recogniser and scores how many
/// words were recognised.
class ShadowingScreen extends ConsumerStatefulWidget {
  const ShadowingScreen({super.key, required this.lesson});
  final Lesson lesson;

  @override
  ConsumerState<ShadowingScreen> createState() => _ShadowingScreenState();
}

class _ShadowingScreenState extends ConsumerState<ShadowingScreen> {
  late final SpeechPlayer _tts = ref.read(speechPlayerProvider);
  late final AzurePronunciationScorer _azure = ref.read(azureScorerProvider);
  final _recorder = AudioRecorder();
  final _playback = AudioPlayer();
  final _stt = SpeechToText();

  int _index = 0;
  _Phase _phase = _Phase.idle;
  bool _showText = true;
  String _heard = '';
  String? _recordingPath;
  PronunciationResult? _result;
  String? _error;
  final _scores = <double>[];
  bool _done = false;

  Sentence get _sentence => widget.lesson.sentences[_index];
  bool get _useAzure => _azure.isConfigured;

  @override
  void initState() {
    super.initState();
    _showText = widget.lesson.level.index <= Level.b1.index;
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void dispose() {
    _tts.stop();
    _recorder.dispose();
    _playback.dispose();
    _stt.cancel();
    super.dispose();
  }

  Future<void> _play({bool slow = false}) async {
    final settings = ref.read(settingsProvider);
    await _tts.speak(
      _sentence.text,
      accent: settings.accentFor(_index),
      speed: slow ? settings.effectiveSpeed * 0.7 : settings.effectiveSpeed,
    );
  }

  Future<void> _start() async {
    final s = ref.read(stringsProvider);
    await _tts.stop();
    setState(() {
      _error = null;
      _heard = '';
      _result = null;
    });
    if (_useAzure) {
      if (!await _recorder.hasPermission()) {
        setState(() => _error = s.t('micDenied'));
        return;
      }
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/shadow_${_sentence.id}.wav';
      await _recorder.start(
        const RecordConfig(
            encoder: AudioEncoder.wav, sampleRate: 16000, numChannels: 1),
        path: path,
      );
      setState(() {
        _recordingPath = path;
        _phase = _Phase.capturing;
      });
    } else {
      final ok = await _stt.initialize(
        onError: (e) => _finishDevice(),
        onStatus: (status) {
          if (status == SpeechToText.doneStatus &&
              _phase == _Phase.capturing) {
            _finishDevice();
          }
        },
      );
      if (!ok) {
        setState(() => _error = s.t('speechUnavailable'));
        return;
      }
      final accent = ref.read(settingsProvider).accentFor(_index);
      setState(() => _phase = _Phase.capturing);
      await _stt.listen(
        onResult: (r) {
          setState(() => _heard = r.recognizedWords);
          if (r.finalResult) _finishDevice();
        },
        listenOptions: SpeechListenOptions(
          partialResults: true,
          localeId: accent.locale.replaceAll('-', '_'),
          listenFor: const Duration(seconds: 20),
          pauseFor: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _stop() async {
    if (_useAzure) {
      final path = await _recorder.stop();
      if (path == null) return;
      setState(() => _phase = _Phase.scoring);
      try {
        final result = await _azure.score(
          wav: File(path),
          referenceText: _sentence.text,
          accent: ref.read(settingsProvider).accentFor(_index),
        );
        _save(result);
      } catch (e) {
        setState(() {
          _phase = _Phase.idle;
          _error = e.toString();
        });
      }
    } else {
      await _stt.stop();
      _finishDevice();
    }
  }

  void _finishDevice() {
    if (!mounted || _phase != _Phase.capturing) return;
    _save(scoreFromTranscript(_sentence.text, _heard));
  }

  void _save(PronunciationResult result) {
    ref.read(progressProvider.notifier).record(
          mode: PracticeMode.shadowing,
          sentenceId: _sentence.id,
          score: result.overall.round(),
          missedWords: result.weakWords,
        );
    setState(() {
      _result = result;
      _scores.add(result.overall);
      _phase = _Phase.result;
    });
  }

  Future<void> _playMine() async {
    final path = _recordingPath;
    if (path == null) return;
    await _tts.stop();
    await _playback.setFilePath(path);
    await _playback.play();
  }

  Future<void> _compare() async {
    await _play();
    await _playMine();
  }

  void _next() {
    if (_index + 1 >= widget.lesson.sentences.length) {
      setState(() => _done = true);
      return;
    }
    setState(() {
      _index++;
      _phase = _Phase.idle;
      _result = null;
      _recordingPath = null;
      _heard = '';
      _error = null;
    });
    _play();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.s;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('shadowing'))),
      body: _done
          ? LessonCompleteView(
              s: s,
              average: _scores.isEmpty
                  ? 0
                  : _scores.reduce((a, b) => a + b) / _scores.length)
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ProgressHeader(
                      index: _index, total: widget.lesson.sentences.length),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_result != null)
                            _ColoredSentence(result: _result!)
                          else if (_showText || _phase == _Phase.result)
                            Text(_sentence.text,
                                style: theme.textTheme.titleLarge)
                          else
                            Text('• • •',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleLarge),
                          if (_sentence.glossVi != null &&
                              widget.lesson.level.index <=
                                  Level.a2.index) ...[
                            const SizedBox(height: 8),
                            Text(_sentence.glossVi!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                    fontStyle: FontStyle.italic)),
                          ],
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () =>
                                  setState(() => _showText = !_showText),
                              child: Text(_showText
                                  ? s.t('hideText')
                                  : s.t('showText')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PlayButtons(
                      s: s,
                      onPlay: _play,
                      onPlaySlow: () => _play(slow: true)),
                  const SizedBox(height: 24),
                  Center(child: _recordButton(s)),
                  if (_phase == _Phase.capturing && !_useAzure) ...[
                    const SizedBox(height: 12),
                    Text(_heard.isEmpty ? s.t('listening') : _heard,
                        textAlign: TextAlign.center),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error)),
                  ],
                  if (_result != null) ...[
                    const SizedBox(height: 24),
                    _ScoreBreakdown(s: s, result: _result!),
                    if (_recordingPath != null) ...[
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _playMine,
                            icon: const Icon(Icons.person),
                            label: Text(s.t('myRecording')),
                          ),
                          OutlinedButton.icon(
                            onPressed: _compare,
                            icon: const Icon(Icons.compare_arrows),
                            label: Text(
                                '${s.t('original')} + ${s.t('myRecording')}'),
                          ),
                        ],
                      ),
                    ],
                    if (_result!.recognized != null &&
                        _result!.recognized!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text('${s.t('youSaid')}: "${_result!.recognized}"',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                        key: const Key('next'),
                        onPressed: _next,
                        child: Text(s.t('next'))),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _recordButton(S s) {
    return switch (_phase) {
      _Phase.capturing => FilledButton.icon(
          key: const Key('stop'),
          style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              minimumSize: const Size(180, 56)),
          onPressed: _stop,
          icon: const Icon(Icons.stop),
          label: Text(s.t('stop')),
        ),
      _Phase.scoring => const SizedBox(
          height: 56, child: Center(child: CircularProgressIndicator())),
      _ => FilledButton.icon(
          key: const Key('record'),
          style: FilledButton.styleFrom(minimumSize: const Size(180, 56)),
          onPressed: _start,
          icon: const Icon(Icons.mic),
          label: Text(_phase == _Phase.result ? s.t('tryAgain') : s.t('record')),
        ),
    };
  }
}

class _ColoredSentence extends StatelessWidget {
  const _ColoredSentence({required this.result});
  final PronunciationResult result;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.titleLarge!;
    return Text.rich(TextSpan(children: [
      for (final w in result.words)
        TextSpan(
          text: '${w.word} ',
          style: base.copyWith(
            color: scoreColor(context, w.score),
            decoration: w.errorType == 'Omission'
                ? TextDecoration.underline
                : null,
          ),
        ),
    ]));
  }
}

class _ScoreBreakdown extends StatelessWidget {
  const _ScoreBreakdown({required this.s, required this.result});
  final S s;
  final PronunciationResult result;

  @override
  Widget build(BuildContext context) {
    final parts = <(String, double?)>[
      (s.t('accuracy'), result.accuracy),
      (s.t('fluency'), result.fluency),
      (s.t('completeness'), result.completeness),
      (s.t('prosody'), result.prosody),
    ].where((p) => p.$2 != null).toList();
    return Column(
      children: [
        ScoreCircle(score: result.overall, label: s.t('score')),
        const SizedBox(height: 12),
        for (final (label, value) in parts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(width: 120, child: Text(label)),
                Expanded(
                  child: LinearProgressIndicator(
                    value: value! / 100,
                    color: scoreColor(context, value),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(
                    width: 40,
                    child: Text(value.round().toString(),
                        textAlign: TextAlign.end)),
              ],
            ),
          ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models.dart';
import '../../core/progress.dart';
import '../../core/settings.dart';
import '../../core/strings.dart';
import '../../core/tts.dart';
import '../../core/word_diff.dart';
import '../common/practice_widgets.dart';

class DictationScreen extends ConsumerStatefulWidget {
  const DictationScreen({super.key, required this.lesson});
  final Lesson lesson;

  @override
  ConsumerState<DictationScreen> createState() => _DictationScreenState();
}

class _DictationScreenState extends ConsumerState<DictationScreen> {
  final _controller = TextEditingController();
  int _index = 0;
  int _replays = 0;
  bool _showHint = false;
  DiffResult? _result;
  final _scores = <int>[];
  bool _done = false;
  late final SpeechPlayer _player = ref.read(speechPlayerProvider);

  Sentence get _sentence => widget.lesson.sentences[_index];

  @override
  void initState() {
    super.initState();
    _showHint = widget.lesson.level.usesGapFill;
    _player; // resolve while mounted
    WidgetsBinding.instance.addPostFrameCallback((_) => _play(auto: true));
  }

  @override
  void dispose() {
    _controller.dispose();
    _player.stop();
    super.dispose();
  }

  Future<void> _play({bool slow = false, bool auto = false}) async {
    final settings = ref.read(settingsProvider);
    // The automatic first play is not a replay.
    if (!auto) setState(() => _replays++);
    await _player.speak(
          _sentence.text,
          accent: settings.accentFor(_index),
          speed: slow ? settings.effectiveSpeed * 0.7 : settings.effectiveSpeed,
        );
  }

  void _check() {
    final result = diffWords(_sentence.text, _controller.text);
    ref.read(progressProvider.notifier).record(
          mode: PracticeMode.dictation,
          sentenceId: _sentence.id,
          score: result.score,
          missedWords: result.missedWords,
        );
    setState(() {
      _result = result;
      _scores.add(result.score);
    });
  }

  void _next() {
    if (_index + 1 >= widget.lesson.sentences.length) {
      setState(() => _done = true);
      return;
    }
    setState(() {
      _index++;
      _replays = 0;
      _result = null;
      _controller.clear();
    });
    _play(auto: true);
  }

  void _retry() {
    setState(() {
      _result = null;
      _scores.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.s;
    final total = widget.lesson.sentences.length;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('dictation'))),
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
                  ProgressHeader(index: _index, total: total),
                  const SizedBox(height: 24),
                  PlayButtons(
                    s: s,
                    onPlay: _play,
                    onPlaySlow: () => _play(slow: true),
                    trailing: Text('${s.t('replays')}: $_replays'),
                  ),
                  const SizedBox(height: 16),
                  if (_result == null) ...[
                    Row(
                      children: [
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () =>
                              setState(() => _showHint = !_showHint),
                          icon: Icon(_showHint
                              ? Icons.lightbulb
                              : Icons.lightbulb_outline),
                          label: Text(s.t('hint')),
                        ),
                      ],
                    ),
                    if (_showHint)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(gapFillHint(_sentence.text),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(letterSpacing: 1.2)),
                      ),
                    TextField(
                      key: const Key('dictation-input'),
                      controller: _controller,
                      autofocus: true,
                      minLines: 2,
                      maxLines: 4,
                      autocorrect: false,
                      enableSuggestions: false,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: s.t('typeHere'),
                      ),
                      onSubmitted: (_) => _check(),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('check'),
                      onPressed: _check,
                      child: Text(s.t('check')),
                    ),
                  ] else
                    _ResultView(
                      s: s,
                      sentence: _sentence,
                      result: _result!,
                      showVi: widget.lesson.level.index <= Level.a2.index,
                      onRetry: _retry,
                      onNext: _next,
                    ),
                ],
              ),
            ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.s,
    required this.sentence,
    required this.result,
    required this.showVi,
    required this.onRetry,
    required this.onNext,
  });
  final S s;
  final Sentence sentence;
  final DiffResult result;
  final bool showVi;
  final VoidCallback onRetry;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.textTheme.titleMedium!;
    final spans = <InlineSpan>[];
    for (final t in result.tokens) {
      final style = switch (t.status) {
        TokenStatus.correct => base.copyWith(color: Colors.green.shade700),
        TokenStatus.missing => base.copyWith(
            color: theme.colorScheme.error,
            decoration: TextDecoration.underline),
        TokenStatus.wrong => base.copyWith(color: Colors.orange.shade800),
        TokenStatus.extra => base.copyWith(
            color: theme.colorScheme.outline,
            decoration: TextDecoration.lineThrough),
      };
      final text = switch (t.status) {
        TokenStatus.missing => '[${t.expected}]',
        TokenStatus.wrong => '${t.typed}→${t.expected}',
        TokenStatus.extra => t.typed!,
        TokenStatus.correct => t.expected!,
      };
      spans.add(TextSpan(text: '$text ', style: style));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: ScoreCircle(score: result.score, label: s.t('score'))),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text.rich(TextSpan(children: spans),
                key: const Key('diff')),
          ),
        ),
        const SizedBox(height: 8),
        Text(s.t('correctAnswer'), style: theme.textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(sentence.text, style: theme.textTheme.titleMedium),
        if (showVi && sentence.glossVi != null) ...[
          const SizedBox(height: 4),
          Text(sentence.glossVi!,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontStyle: FontStyle.italic)),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                  onPressed: onRetry, child: Text(s.t('tryAgain'))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                  key: const Key('next'),
                  onPressed: onNext,
                  child: Text(s.t('next'))),
            ),
          ],
        ),
      ],
    );
  }
}

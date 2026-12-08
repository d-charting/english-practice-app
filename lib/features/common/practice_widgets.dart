import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';

Color scoreColor(BuildContext context, num score) {
  if (score >= 80) return Colors.green.shade600;
  if (score >= 60) return Colors.orange.shade700;
  return Theme.of(context).colorScheme.error;
}

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key, required this.index, required this.total});
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(value: (index + 1) / total),
          const SizedBox(height: 8),
          Text('${index + 1} / $total',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge),
        ],
      );
}

class PlayButtons extends StatelessWidget {
  const PlayButtons({
    super.key,
    required this.s,
    required this.onPlay,
    required this.onPlaySlow,
    this.trailing,
  });
  final S s;
  final VoidCallback onPlay;
  final VoidCallback onPlaySlow;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            key: const Key('play'),
            onPressed: onPlay,
            icon: const Icon(Icons.volume_up),
            label: Text(s.t('play')),
          ),
          OutlinedButton.icon(
            key: const Key('play-slow'),
            onPressed: onPlaySlow,
            icon: const Icon(Icons.slow_motion_video),
            label: Text(s.t('playSlow')),
          ),
          ?trailing,
        ],
      );
}

class ScoreCircle extends StatelessWidget {
  const ScoreCircle({super.key, required this.score, this.label});
  final num score;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = scoreColor(context, score);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: c, width: 4),
          ),
          child: Text(score.round().toString(),
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: c, fontWeight: FontWeight.bold)),
        ),
        if (label != null) ...[
          const SizedBox(height: 4),
          Text(label!, style: Theme.of(context).textTheme.labelMedium),
        ],
      ],
    );
  }
}

class LessonCompleteView extends StatelessWidget {
  const LessonCompleteView({super.key, required this.s, required this.average});
  final S s;
  final double average;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events, size: 64, color: Colors.amber),
              const SizedBox(height: 12),
              Text(s.t('lessonDone'),
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              ScoreCircle(score: average, label: s.t('average')),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(s.t('backToLessons')),
              ),
            ],
          ),
        ),
      );
}

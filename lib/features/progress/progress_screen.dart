import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/content_repository.dart';
import '../../core/models.dart';
import '../../core/progress.dart';
import '../../core/strings.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.s;
    final progress = ref.watch(progressProvider);
    final lessons = ref.watch(lessonsProvider).value ?? const <Lesson>[];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('progress'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                    icon: Icons.local_fire_department,
                    value: progress.streak(DateTime.now()).toString(),
                    label: s.t('streak')),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                    icon: Icons.check_circle_outline,
                    value: progress.sentencesPracticed.toString(),
                    label: s.t('practiced')),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(s.t('byLevel'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final level in Level.values)
                  () {
                    final ids = lessons
                        .where((l) => l.level == level)
                        .expand((l) => l.sentences.map((x) => x.id))
                        .toList();
                    final d = progress.average(PracticeMode.dictation, ids);
                    final sh = progress.average(PracticeMode.shadowing, ids);
                    return ListTile(
                      leading: CircleAvatar(child: Text(level.code)),
                      title: Text(s.t(level.name)),
                      trailing: Text(
                          '${s.t('dictation')}: ${d?.round() ?? '–'}   ${s.t('shadowing')}: ${sh?.round() ?? '–'}'),
                    );
                  }(),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(s.t('reviewWords'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (progress.reviewWords.isEmpty)
            Text(s.t('noReviewWords'))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final w in progress.reviewWords)
                  InputChip(
                    label: Text(w),
                    onDeleted: () => ref
                        .read(progressProvider.notifier)
                        .removeReviewWord(w),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.headlineMedium),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}

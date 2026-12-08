import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/content_repository.dart';
import '../../core/models.dart';
import '../../core/progress.dart';
import '../../core/settings.dart';
import '../../core/strings.dart';
import 'lesson_screen.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.s;
    final settings = ref.watch(settingsProvider);
    final lessons = ref.watch(lessonsProvider);
    final progress = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('appTitle'))),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final l in Level.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(l.code),
                      selected: settings.level == l,
                      onSelected: (_) =>
                          ref.read(settingsProvider.notifier).setLevel(l),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('${settings.level.code} · ${s.t(settings.level.name)}',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
          Expanded(
            child: lessons.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (all) {
                final list =
                    all.where((l) => l.level == settings.level).toList();
                if (list.isEmpty) return Center(child: Text(s.t('noLessons')));
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final lesson = list[i];
                    final ids = lesson.sentences.map((x) => x.id);
                    final d = progress.average(PracticeMode.dictation, ids);
                    final sh = progress.average(PracticeMode.shadowing, ids);
                    return Card(
                      child: ListTile(
                        title: Text(s.lang == 'vi'
                            ? lesson.titleVi
                            : lesson.title),
                        subtitle: Text(
                            '${lesson.topic} · ${lesson.sentences.length} ${s.t('sentences')}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ScoreBadge(icon: Icons.keyboard, score: d),
                            const SizedBox(width: 8),
                            _ScoreBadge(icon: Icons.mic, score: sh),
                          ],
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => LessonScreen(lesson: lesson)),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.icon, required this.score});
  final IconData icon;
  final double? score;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16),
        Text(score == null ? '–' : score!.round().toString(),
            style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

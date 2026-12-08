import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models.dart';
import '../../core/strings.dart';
import '../dictation/dictation_screen.dart';
import '../shadowing/shadowing_screen.dart';

class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key, required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.s;
    return Scaffold(
      appBar: AppBar(
          title: Text(s.lang == 'vi' ? lesson.titleVi : lesson.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${lesson.level.code} · ${lesson.topic}',
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 16),
          _ModeCard(
            icon: Icons.keyboard_alt_outlined,
            title: s.t('dictation'),
            subtitle: s.t('dictationDesc'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => DictationScreen(lesson: lesson))),
          ),
          _ModeCard(
            icon: Icons.record_voice_over_outlined,
            title: s.t('shadowing'),
            subtitle: s.t('shadowingDesc'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ShadowingScreen(lesson: lesson))),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          leading: Icon(icon, size: 36),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}

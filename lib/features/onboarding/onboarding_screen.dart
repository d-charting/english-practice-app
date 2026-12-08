import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models.dart';
import '../../core/settings.dart';
import '../../core/strings.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  Level _level = Level.a1;
  String _lang = 'vi';

  @override
  Widget build(BuildContext context) {
    final s = S(_lang);
    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            key: const Key('start'),
            onPressed: () => ref
                .read(settingsProvider.notifier)
                .completeOnboarding(_level, _lang),
            child: Text(s.t('start')),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'vi', label: Text('Tiếng Việt')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {_lang},
              onSelectionChanged: (v) => setState(() => _lang = v.first),
            ),
            const SizedBox(height: 32),
            Text(s.t('welcome'),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(s.t('welcomeDesc')),
            const SizedBox(height: 16),
            for (final l in Level.values)
              Card(
                key: Key('level-${l.code}'),
                color: l == _level
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                child: ListTile(
                  leading: CircleAvatar(child: Text(l.code)),
                  title: Text(s.t(l.name)),
                  trailing: l == _level ? const Icon(Icons.check) : null,
                  onTap: () => setState(() => _level = l),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models.dart';
import '../../core/scoring.dart';
import '../../core/settings.dart';
import '../../core/strings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.s;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final azure = ref.watch(azureScorerProvider).isConfigured;
    final theme = Theme.of(context);

    Widget section(String title, Widget child) => Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              child,
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          section(
            s.t('level'),
            Wrap(
              spacing: 8,
              children: [
                for (final l in Level.values)
                  ChoiceChip(
                    label: Text(l.code),
                    selected: settings.level == l,
                    onSelected: (_) => notifier.setLevel(l),
                  ),
              ],
            ),
          ),
          section(
            s.t('accent'),
            SegmentedButton<AccentChoice>(
              segments: [
                ButtonSegment(
                    value: AccentChoice.us, label: Text(s.t('accentUs'))),
                ButtonSegment(
                    value: AccentChoice.uk, label: Text(s.t('accentUk'))),
                ButtonSegment(
                    value: AccentChoice.both, label: Text(s.t('accentBoth'))),
              ],
              selected: {settings.accent},
              onSelectionChanged: (v) => notifier.setAccent(v.first),
            ),
          ),
          section(
            s.t('interfaceLanguage'),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'en', label: Text('English')),
                ButtonSegment(value: 'vi', label: Text('Tiếng Việt')),
              ],
              selected: {settings.uiLanguage},
              onSelectionChanged: (v) => notifier.setUiLanguage(v.first),
            ),
          ),
          section(
            '${s.t('speed')}: ${settings.effectiveSpeed.toStringAsFixed(2)}x'
            '${settings.speed == null ? ' (${s.t('speedAuto')})' : ''}',
            Row(
              children: [
                Expanded(
                  child: Slider(
                    min: 0.5,
                    max: 1.25,
                    divisions: 15,
                    value: settings.effectiveSpeed,
                    onChanged: notifier.setSpeed,
                  ),
                ),
                TextButton(
                  onPressed: () => notifier.setSpeed(null),
                  child: Text(s.t('speedAuto')),
                ),
              ],
            ),
          ),
          section(
            s.t('scoring'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(azure ? Icons.verified : Icons.phone_android),
              title: Text(azure ? s.t('scoringAzure') : s.t('scoringDevice')),
            ),
          ),
        ],
      ),
    );
  }
}

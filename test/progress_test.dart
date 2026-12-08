import 'package:english_practice/core/models.dart';
import 'package:english_practice/core/progress.dart';
import 'package:english_practice/core/settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> makeContainer() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)]);
}

void main() {
  test('keeps the best score and collects missed words', () async {
    final c = await makeContainer();
    final n = c.read(progressProvider.notifier);
    n.record(mode: PracticeMode.dictation, sentenceId: 's1', score: 60, missedWords: ['Bus']);
    n.record(mode: PracticeMode.dictation, sentenceId: 's1', score: 40, missedWords: ['bus', 'work']);
    final p = c.read(progressProvider);
    expect(p.bestFor(PracticeMode.dictation, 's1'), 60);
    expect(p.reviewWords, ['bus', 'work']);
  });

  test('streak counts consecutive days', () async {
    final c = await makeContainer();
    final n = c.read(progressProvider.notifier);
    for (final d in [5, 6, 7]) {
      n.record(mode: PracticeMode.shadowing, sentenceId: 's$d', score: 80, now: DateTime(2026, 12, d));
    }
    expect(c.read(progressProvider).streak(DateTime(2026, 12, 7)), 3);
    expect(c.read(progressProvider).streak(DateTime(2026, 12, 8)), 3);
    expect(c.read(progressProvider).streak(DateTime(2026, 12, 10)), 0);
  });

  test('settings persist and "both" alternates accents', () async {
    final c = await makeContainer();
    c.read(settingsProvider.notifier).setAccent(AccentChoice.both);
    final s = c.read(settingsProvider);
    expect(s.accentFor(0), Accent.us);
    expect(s.accentFor(1), Accent.uk);
    expect(s.effectiveSpeed, Level.a1.defaultSpeed);
  });
}

import 'dart:io';

import 'package:english_practice/app/app.dart';
import 'package:english_practice/core/content_repository.dart';
import 'package:english_practice/core/models.dart';
import 'package:english_practice/core/settings.dart';
import 'package:english_practice/core/tts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeSpeechPlayer extends SpeechPlayer {
  final spoken = <String>[];
  @override
  Future<void> speak(String text, {required Accent accent, double speed = 1.0}) async =>
      spoken.add(text);
  @override
  Future<void> stop() async {}
}

ContentRepository testContent() => ContentRepository(
    loader: () async => File('assets/content/lessons.json').readAsStringSync());

void main() {
  testWidgets('onboarding, library and a dictation answer', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final tts = FakeSpeechPlayer();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        contentRepositoryProvider.overrideWithValue(testContent()),
        speechPlayerProvider.overrideWithValue(tts),
      ],
      child: const EnglishPracticeApp(),
    ));
    await tester.pumpAndSettle();

    // Onboarding defaults to Vietnamese; switch to English and start at A1.
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('start')));
    await tester.pumpAndSettle();

    expect(find.text('Meeting new people'), findsOneWidget);
    await tester.tap(find.text('Meeting new people'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dictation'));
    await tester.pumpAndSettle();

    expect(tts.spoken, ['Hello, my name is Anna.']);
    await tester.enterText(find.byKey(const Key('dictation-input')), 'hello my name is anna');
    await tester.tap(find.byKey(const Key('check')));
    await tester.pumpAndSettle();
    expect(find.text('100'), findsOneWidget);
    expect(prefs.getString('progress_v1'), contains('dictation:a1-greetings-1'));
  });

  testWidgets('interface switches to Vietnamese', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarded': true, 'uiLanguage': 'vi'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        contentRepositoryProvider.overrideWithValue(testContent()),
        speechPlayerProvider.overrideWithValue(FakeSpeechPlayer()),
      ],
      child: const EnglishPracticeApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Gặp gỡ người mới'), findsOneWidget);
    expect(find.text('Tiến độ'), findsOneWidget);
  });
}

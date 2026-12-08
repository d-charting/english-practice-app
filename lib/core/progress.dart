import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';
import 'settings.dart';

class ProgressState {
  const ProgressState({
    this.best = const {},
    this.practiceDays = const [],
    this.reviewWords = const [],
  });

  /// "mode:sentenceId" -> best score 0..100.
  final Map<String, int> best;

  /// ISO dates (yyyy-mm-dd) with at least one attempt, sorted.
  final List<String> practiceDays;

  /// Words missed in dictation or shadowing, newest first, unique.
  final List<String> reviewWords;

  int? bestFor(PracticeMode mode, String sentenceId) =>
      best['${mode.name}:$sentenceId'];

  int get sentencesPracticed => best.length;

  /// Consecutive days up to today (or yesterday) with practice.
  int streak(DateTime today) {
    final days = practiceDays.toSet();
    var d = DateTime(today.year, today.month, today.day);
    if (!days.contains(_iso(d))) {
      d = d.subtract(const Duration(days: 1));
    }
    var n = 0;
    while (days.contains(_iso(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Average best score for a mode over the given sentence ids.
  double? average(PracticeMode mode, Iterable<String> sentenceIds) {
    final scores = sentenceIds
        .map((id) => bestFor(mode, id))
        .whereType<int>()
        .toList();
    if (scores.isEmpty) return null;
    return scores.reduce((a, b) => a + b) / scores.length;
  }

  Map<String, dynamic> toJson() => {
        'best': best,
        'days': practiceDays,
        'review': reviewWords,
      };

  factory ProgressState.fromJson(Map<String, dynamic> j) => ProgressState(
        best: (j['best'] as Map? ?? {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
        practiceDays: List<String>.from(j['days'] as List? ?? const []),
        reviewWords: List<String>.from(j['review'] as List? ?? const []),
      );
}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class ProgressNotifier extends Notifier<ProgressState> {
  static const _key = 'progress_v1';

  @override
  ProgressState build() {
    final raw = ref.read(sharedPrefsProvider).getString(_key);
    if (raw == null) return const ProgressState();
    try {
      return ProgressState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ProgressState();
    }
  }

  void record({
    required PracticeMode mode,
    required String sentenceId,
    required int score,
    List<String> missedWords = const [],
    DateTime? now,
  }) {
    final key = '${mode.name}:$sentenceId';
    final best = Map<String, int>.from(state.best);
    if ((best[key] ?? -1) < score) best[key] = score;

    final today = _iso(now ?? DateTime.now());
    final days = {...state.practiceDays, today}.toList()..sort();

    final review = <String>[
      ...missedWords.map((w) => w.toLowerCase()),
      ...state.reviewWords,
    ];
    final unique = <String>[];
    for (final w in review) {
      if (!unique.contains(w)) unique.add(w);
    }

    state = ProgressState(
      best: best,
      practiceDays: days,
      reviewWords: unique.take(200).toList(),
    );
    ref.read(sharedPrefsProvider).setString(_key, jsonEncode(state.toJson()));
  }

  void removeReviewWord(String word) {
    state = ProgressState(
      best: state.best,
      practiceDays: state.practiceDays,
      reviewWords: state.reviewWords.where((w) => w != word).toList(),
    );
    ref.read(sharedPrefsProvider).setString(_key, jsonEncode(state.toJson()));
  }
}

final progressProvider =
    NotifierProvider<ProgressNotifier, ProgressState>(ProgressNotifier.new);

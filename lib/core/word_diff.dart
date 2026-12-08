/// Word-level comparison used by dictation checking and by the
/// on-device shadowing check.
library;

enum TokenStatus { correct, missing, extra, wrong }

class DiffToken {
  const DiffToken(this.expected, this.typed, this.status);

  /// The word from the transcript (null for extra words).
  final String? expected;

  /// What the learner typed or said (null for missing words).
  final String? typed;
  final TokenStatus status;

  @override
  String toString() => '$status($expected|$typed)';
}

class DiffResult {
  const DiffResult(this.tokens);
  final List<DiffToken> tokens;

  int get expectedCount => tokens.where((t) => t.expected != null).length;
  int get correctCount =>
      tokens.where((t) => t.status == TokenStatus.correct).length;
  int get extraCount =>
      tokens.where((t) => t.status == TokenStatus.extra).length;

  /// 0 to 100. Extra words cost a little so typing everything is not free.
  int get score {
    if (expectedCount == 0) return 0;
    final raw = (correctCount - 0.5 * extraCount) / expectedCount;
    return (raw.clamp(0, 1) * 100).round();
  }

  bool get isPerfect => score == 100;

  List<String> get missedWords => tokens
      .where((t) => t.status != TokenStatus.correct && t.expected != null)
      .map((t) => t.expected!)
      .toList();
}

const _contractions = {
  "i'm": 'i am',
  "you're": 'you are',
  "we're": 'we are',
  "they're": 'they are',
  "he's": 'he is',
  "she's": 'she is',
  "it's": 'it is',
  "that's": 'that is',
  "there's": 'there is',
  "what's": 'what is',
  "i've": 'i have',
  "you've": 'you have',
  "we've": 'we have',
  "they've": 'they have',
  "i'll": 'i will',
  "you'll": 'you will',
  "we'll": 'we will',
  "they'll": 'they will',
  "it'll": 'it will',
  "i'd": 'i would',
  "you'd": 'you would',
  "we'd": 'we would',
  "they'd": 'they would',
  "don't": 'do not',
  "doesn't": 'does not',
  "didn't": 'did not',
  "isn't": 'is not',
  "aren't": 'are not',
  "wasn't": 'was not',
  "weren't": 'were not',
  "can't": 'cannot',
  "couldn't": 'could not',
  "won't": 'will not',
  "wouldn't": 'would not',
  "shouldn't": 'should not',
  "haven't": 'have not',
  "hasn't": 'has not',
  "let's": 'let us',
};

/// Lowercases, unifies apostrophes, strips punctuation and expands
/// contractions, so "I'm here." and "i am here" compare equal.
List<String> normalizeWords(String input) {
  final cleaned = input
      .toLowerCase()
      .replaceAll(RegExp('[‘’`]'), "'")
      .replaceAll(RegExp(r"[^a-z0-9'\s-]"), ' ')
      .replaceAll('-', ' ');
  final words = <String>[];
  for (final raw in cleaned.split(RegExp(r'\s+'))) {
    var w = raw.replaceAll(RegExp(r"^'+|'+$"), '');
    if (w.isEmpty) continue;
    final expanded = _contractions[w];
    if (expanded != null) {
      words.addAll(expanded.split(' '));
    } else {
      words.add(w);
    }
  }
  return words;
}

/// Aligns typed words to expected words with a longest common subsequence,
/// then pairs leftover words in the same gap as "wrong" (misspelled).
DiffResult diffWords(String expectedText, String typedText) {
  final exp = normalizeWords(expectedText);
  final got = normalizeWords(typedText);
  final n = exp.length, m = got.length;

  final lcs = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      lcs[i][j] = exp[i] == got[j]
          ? lcs[i + 1][j + 1] + 1
          : (lcs[i + 1][j] >= lcs[i][j + 1] ? lcs[i + 1][j] : lcs[i][j + 1]);
    }
  }

  final tokens = <DiffToken>[];
  final gapExp = <String>[];
  final gapGot = <String>[];

  void flushGap() {
    final paired = gapExp.length < gapGot.length ? gapExp.length : gapGot.length;
    for (var k = 0; k < paired; k++) {
      tokens.add(DiffToken(gapExp[k], gapGot[k], TokenStatus.wrong));
    }
    for (var k = paired; k < gapExp.length; k++) {
      tokens.add(DiffToken(gapExp[k], null, TokenStatus.missing));
    }
    for (var k = paired; k < gapGot.length; k++) {
      tokens.add(DiffToken(null, gapGot[k], TokenStatus.extra));
    }
    gapExp.clear();
    gapGot.clear();
  }

  var i = 0, j = 0;
  while (i < n && j < m) {
    if (exp[i] == got[j]) {
      flushGap();
      tokens.add(DiffToken(exp[i], got[j], TokenStatus.correct));
      i++;
      j++;
    } else if (lcs[i + 1][j] >= lcs[i][j + 1]) {
      gapExp.add(exp[i++]);
    } else {
      gapGot.add(got[j++]);
    }
  }
  while (i < n) {
    gapExp.add(exp[i++]);
  }
  while (j < m) {
    gapGot.add(got[j++]);
  }
  flushGap();
  return DiffResult(tokens);
}

/// Builds a gap-fill hint: every third content word (longer than 3 letters)
/// is blanked, starting from the second one.
String gapFillHint(String text) {
  final parts = text.split(' ');
  var count = 0;
  return parts.map((p) {
    final letters = p.replaceAll(RegExp(r'[^A-Za-z]'), '');
    if (letters.length > 3) {
      count++;
      if (count % 3 == 2 || count == 1 && parts.length <= 4) {
        return p.replaceAll(letters, '_' * letters.length);
      }
    }
    return p;
  }).join(' ');
}

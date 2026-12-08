import 'package:english_practice/core/word_diff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeWords', () {
    test('ignores case and punctuation', () {
      expect(normalizeWords('Hello, my name is Anna.'),
          ['hello', 'my', 'name', 'is', 'anna']);
    });

    test('expands contractions and curly apostrophes', () {
      expect(normalizeWords('I’m sure it’s fine'),
          ['i', 'am', 'sure', 'it', 'is', 'fine']);
    });

    test('splits hyphenated words', () {
      expect(normalizeWords('nine-to-five'), ['nine', 'to', 'five']);
    });
  });

  group('diffWords', () {
    test('perfect answer scores 100', () {
      final r = diffWords('Nice to meet you.', 'nice to meet you');
      expect(r.score, 100);
      expect(r.isPerfect, isTrue);
    });

    test('contraction typed in full counts as correct', () {
      expect(diffWords("I'm from Vietnam.", 'I am from Vietnam').score, 100);
    });

    test('marks missing words', () {
      final r = diffWords('I go to work by bus.', 'I go work by bus');
      expect(r.tokens.where((t) => t.status == TokenStatus.missing).single.expected,
          'to');
      expect(r.score, 83);
      expect(r.missedWords, ['to']);
    });

    test('pairs misspellings as wrong', () {
      final r = diffWords('I eat breakfast with my family.',
          'I eat brekfast with my family');
      final wrong = r.tokens.singleWhere((t) => t.status == TokenStatus.wrong);
      expect(wrong.expected, 'breakfast');
      expect(wrong.typed, 'brekfast');
    });

    test('extra words lower the score', () {
      final r = diffWords('Thank you.', 'thank you very much');
      expect(r.extraCount, 2);
      expect(r.score, 50);
    });

    test('empty answer scores 0', () {
      expect(diffWords('Hello there.', '').score, 0);
    });
  });

  test('gapFillHint blanks some longer words and keeps the rest', () {
    final hint = gapFillHint('I eat breakfast with my family.');
    expect(hint, contains('_'));
    expect(hint.split(' ').length, 6);
  });
}

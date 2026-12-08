/// CEFR levels supported by the app.
enum Level {
  a1('A1'),
  a2('A2'),
  b1('B1'),
  b2('B2'),
  c1('C1'),
  c2('C2');

  const Level(this.code);
  final String code;

  static Level fromCode(String code) =>
      Level.values.firstWhere((l) => l.code == code.toUpperCase(),
          orElse: () => Level.a1);

  /// Default playback speed for the level (1.0 = normal).
  double get defaultSpeed => switch (this) {
        Level.a1 => 0.8,
        Level.a2 => 0.9,
        _ => 1.0,
      };

  /// Whether the transcript is shown before the learner listens.
  bool get showsTranscriptFirst => index <= Level.a2.index;

  /// Whether dictation offers gap-fill hints by default.
  bool get usesGapFill => index <= Level.a2.index;
}

enum Accent {
  us('en-US'),
  uk('en-GB');

  const Accent(this.locale);
  final String locale;
}

/// Which accents the learner wants to hear.
enum AccentChoice { us, uk, both }

class Sentence {
  const Sentence({required this.id, required this.text, this.glossVi});

  final String id;
  final String text;

  /// Vietnamese meaning, shown for A1 to A2.
  final String? glossVi;

  factory Sentence.fromJson(Map<String, dynamic> json) => Sentence(
        id: json['id'] as String,
        text: json['text'] as String,
        glossVi: json['vi'] as String?,
      );
}

class Lesson {
  const Lesson({
    required this.id,
    required this.level,
    required this.title,
    required this.titleVi,
    required this.topic,
    required this.sentences,
  });

  final String id;
  final Level level;
  final String title;
  final String titleVi;
  final String topic;
  final List<Sentence> sentences;

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
        id: json['id'] as String,
        level: Level.fromCode(json['level'] as String),
        title: json['title'] as String,
        titleVi: json['titleVi'] as String? ?? json['title'] as String,
        topic: json['topic'] as String,
        sentences: (json['sentences'] as List)
            .map((s) => Sentence.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

enum PracticeMode { dictation, shadowing }

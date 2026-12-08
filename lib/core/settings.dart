import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class AppSettings {
  const AppSettings({
    this.level = Level.a1,
    this.accent = AccentChoice.us,
    this.uiLanguage = 'en',
    this.speed,
    this.onboarded = false,
  });

  final Level level;
  final AccentChoice accent;

  /// 'en' or 'vi'.
  final String uiLanguage;

  /// Null means "use the level's default speed".
  final double? speed;
  final bool onboarded;

  double get effectiveSpeed => speed ?? level.defaultSpeed;

  /// Accent for a given sentence. "Both" alternates sentence by sentence.
  Accent accentFor(int sentenceIndex) => switch (accent) {
        AccentChoice.us => Accent.us,
        AccentChoice.uk => Accent.uk,
        AccentChoice.both => sentenceIndex.isEven ? Accent.us : Accent.uk,
      };

  AppSettings copyWith({
    Level? level,
    AccentChoice? accent,
    String? uiLanguage,
    double? speed,
    bool clearSpeed = false,
    bool? onboarded,
  }) =>
      AppSettings(
        level: level ?? this.level,
        accent: accent ?? this.accent,
        uiLanguage: uiLanguage ?? this.uiLanguage,
        speed: clearSpeed ? null : (speed ?? this.speed),
        onboarded: onboarded ?? this.onboarded,
      );
}

/// Provided in main() once SharedPreferences is loaded.
final sharedPrefsProvider =
    Provider<SharedPreferences>((ref) => throw UnimplementedError());

class SettingsNotifier extends Notifier<AppSettings> {
  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final p = _prefs;
    return AppSettings(
      level: Level.fromCode(p.getString('level') ?? 'A1'),
      accent: AccentChoice.values.firstWhere(
          (a) => a.name == p.getString('accent'),
          orElse: () => AccentChoice.us),
      uiLanguage: p.getString('uiLanguage') ?? 'en',
      speed: p.getDouble('speed'),
      onboarded: p.getBool('onboarded') ?? false,
    );
  }

  void _save(AppSettings s) {
    state = s;
    _prefs
      ..setString('level', s.level.code)
      ..setString('accent', s.accent.name)
      ..setString('uiLanguage', s.uiLanguage)
      ..setBool('onboarded', s.onboarded);
    if (s.speed == null) {
      _prefs.remove('speed');
    } else {
      _prefs.setDouble('speed', s.speed!);
    }
  }

  void setLevel(Level level) => _save(state.copyWith(level: level));
  void setAccent(AccentChoice a) => _save(state.copyWith(accent: a));
  void setUiLanguage(String code) => _save(state.copyWith(uiLanguage: code));
  void setSpeed(double? speed) => _save(speed == null
      ? state.copyWith(clearSpeed: true)
      : state.copyWith(speed: speed));
  void completeOnboarding(Level level, String uiLanguage) => _save(
      state.copyWith(level: level, uiLanguage: uiLanguage, onboarded: true));
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

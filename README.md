# English Practice

A Flutter mobile app (Android and iOS) for practising English with **shadowing** and **dictation**, for learners from CEFR **A1 to C2**. The interface is in English and Vietnamese.

## What the MVP does

- **Dictation:** listen to a sentence, type it, and get a word-by-word check (missing, misspelled and extra words). Contractions such as *I'm / I am* count as correct, and case and punctuation are ignored. A1 to A2 lessons show a gap-fill hint and the Vietnamese meaning.
- **Shadowing:** listen, repeat aloud, and get a score.
  - With an Azure Speech key: records a WAV file, plays it back next to the original, and shows Azure pronunciation assessment scores (accuracy, fluency, completeness, prosody, and per word).
  - Without a key: uses the phone's speech recogniser and scores how many words were recognised.
- **Levels A1 to C2:** 12 starter lessons (2 per level, 60 sentences) in `assets/content/lessons.json`. Default speed and transcript visibility change by level.
- **Accents:** American, British, or both (alternating by sentence), played with the phone's built-in voices so lessons work offline.
- **Progress:** streak, sentences practised, best score per sentence, average by level, and a list of missed words to review. Everything is stored on the device.

## Run it

```bash
flutter pub get
flutter run                      # on-device word check only
flutter run \
  --dart-define=AZURE_SPEECH_KEY=<key> \
  --dart-define=AZURE_SPEECH_REGION=southeastasia   # detailed pronunciation scores
```

The Azure key is passed at build time for development only. Before a public release, switch to short-lived tokens issued by a small backend so no key ships inside the app (see the plan).

## Project layout

```
lib/
  app/                 app shell, theme, bottom navigation
  core/
    models.dart        Level, Accent, Lesson, Sentence
    word_diff.dart     dictation and transcript comparison
    scoring.dart       Azure pronunciation assessment + on-device fallback
    tts.dart           sentence playback with device voices
    settings.dart      level, accent, interface language, speed
    progress.dart      scores, streak, review words
    strings.dart       English and Vietnamese interface text
    content_repository.dart
  features/            onboarding, library, dictation, shadowing, progress, settings
assets/content/lessons.json
```

## Tests

```bash
flutter analyze
flutter test
```

CI runs analyze and tests on every pull request and builds a debug APK you can download from the workflow run.

## Not in the MVP yet

Placement quiz, real recorded audio for B1 to C2, cloud TTS, token backend and daily scoring cap, accounts and sync, YouTube mode.

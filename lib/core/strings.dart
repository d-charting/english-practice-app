import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings.dart';

/// Interface text in English and Vietnamese.
///
/// A plain map keeps the MVP simple; it can move to ARB files with
/// gen-l10n once the string list settles.
class S {
  const S(this.lang);
  final String lang;

  static const supported = ['en', 'vi'];

  String t(String key) => (_strings[lang] ?? _strings['en']!)[key] ??
      _strings['en']![key] ??
      key;

  static const _strings = <String, Map<String, String>>{
    'en': {
      'appTitle': 'EchoWrite',
      'library': 'Lessons',
      'progress': 'Progress',
      'settings': 'Settings',
      'level': 'Level',
      'dictation': 'Dictation',
      'dictationDesc': 'Listen and type what you hear',
      'shadowing': 'Shadowing',
      'shadowingDesc': 'Listen, repeat aloud and get a score',
      'sentences': 'sentences',
      'play': 'Play',
      'playSlow': 'Slow',
      'replays': 'Replays',
      'typeHere': 'Type what you hear',
      'check': 'Check',
      'next': 'Next',
      'previous': 'Previous',
      'tryAgain': 'Try again',
      'showText': 'Show text',
      'hideText': 'Hide text',
      'hint': 'Hint',
      'correctAnswer': 'Correct answer',
      'score': 'Score',
      'record': 'Record',
      'stop': 'Stop',
      'listening': 'Listening… say the sentence',
      'myRecording': 'My recording',
      'original': 'Original',
      'accuracy': 'Accuracy',
      'fluency': 'Fluency',
      'completeness': 'Completeness',
      'prosody': 'Prosody',
      'youSaid': 'We heard',
      'lessonDone': 'Lesson complete!',
      'average': 'Average score',
      'backToLessons': 'Back to lessons',
      'streak': 'Day streak',
      'practiced': 'Sentences practised',
      'reviewWords': 'Words to review',
      'noReviewWords': 'No words yet. Missed words from practice show up here.',
      'byLevel': 'Average by level',
      'accent': 'Accent',
      'accentUs': 'American',
      'accentUk': 'British',
      'accentBoth': 'Both',
      'interfaceLanguage': 'Interface language',
      'speed': 'Speed',
      'speedAuto': 'Level default',
      'scoring': 'Pronunciation scoring',
      'scoringAzure': 'Azure pronunciation assessment (detailed)',
      'scoringDevice': 'On-device word check (basic). Add an Azure key for detailed scores.',
      'welcome': 'Welcome to EchoWrite! Pick your level',
      'welcomeDesc': 'You can change it any time in Settings.',
      'start': 'Start',
      'micDenied': 'Microphone permission is needed to practise speaking.',
      'speechUnavailable': 'Speech recognition is not available on this device.',
      'noLessons': 'No lessons for this level yet.',
      'a1': 'Beginner', 'a2': 'Elementary', 'b1': 'Intermediate',
      'b2': 'Upper intermediate', 'c1': 'Advanced', 'c2': 'Proficient',
    },
    'vi': {
      'appTitle': 'EchoWrite',
      'library': 'Bài học',
      'progress': 'Tiến độ',
      'settings': 'Cài đặt',
      'level': 'Trình độ',
      'dictation': 'Nghe chép',
      'dictationDesc': 'Nghe và gõ lại những gì bạn nghe được',
      'shadowing': 'Nói nhại',
      'shadowingDesc': 'Nghe, nói lại thành tiếng và nhận điểm',
      'sentences': 'câu',
      'play': 'Phát',
      'playSlow': 'Chậm',
      'replays': 'Số lần nghe lại',
      'typeHere': 'Gõ những gì bạn nghe được',
      'check': 'Kiểm tra',
      'next': 'Tiếp',
      'previous': 'Trước',
      'tryAgain': 'Thử lại',
      'showText': 'Hiện câu',
      'hideText': 'Ẩn câu',
      'hint': 'Gợi ý',
      'correctAnswer': 'Đáp án đúng',
      'score': 'Điểm',
      'record': 'Ghi âm',
      'stop': 'Dừng',
      'listening': 'Đang nghe… hãy nói câu này',
      'myRecording': 'Giọng của tôi',
      'original': 'Bản gốc',
      'accuracy': 'Độ chính xác',
      'fluency': 'Độ trôi chảy',
      'completeness': 'Độ đầy đủ',
      'prosody': 'Ngữ điệu',
      'youSaid': 'Chúng tôi nghe được',
      'lessonDone': 'Hoàn thành bài học!',
      'average': 'Điểm trung bình',
      'backToLessons': 'Quay lại bài học',
      'streak': 'Chuỗi ngày học',
      'practiced': 'Số câu đã luyện',
      'reviewWords': 'Từ cần ôn lại',
      'noReviewWords': 'Chưa có từ nào. Các từ bạn bỏ lỡ khi luyện tập sẽ hiện ở đây.',
      'byLevel': 'Điểm trung bình theo trình độ',
      'accent': 'Giọng',
      'accentUs': 'Mỹ',
      'accentUk': 'Anh',
      'accentBoth': 'Cả hai',
      'interfaceLanguage': 'Ngôn ngữ giao diện',
      'speed': 'Tốc độ',
      'speedAuto': 'Theo trình độ',
      'scoring': 'Chấm điểm phát âm',
      'scoringAzure': 'Chấm điểm phát âm Azure (chi tiết)',
      'scoringDevice': 'Kiểm tra từ trên máy (cơ bản). Thêm khóa Azure để chấm chi tiết.',
      'welcome': 'Chào mừng đến EchoWrite! Hãy chọn trình độ của bạn',
      'welcomeDesc': 'Bạn có thể đổi bất cứ lúc nào trong Cài đặt.',
      'start': 'Bắt đầu',
      'micDenied': 'Cần quyền micro để luyện nói.',
      'speechUnavailable': 'Thiết bị này không hỗ trợ nhận dạng giọng nói.',
      'noLessons': 'Chưa có bài học cho trình độ này.',
      'a1': 'Mới bắt đầu', 'a2': 'Sơ cấp', 'b1': 'Trung cấp',
      'b2': 'Trung cao cấp', 'c1': 'Cao cấp', 'c2': 'Thành thạo',
    },
  };
}

final stringsProvider =
    Provider((ref) => S(ref.watch(settingsProvider).uiLanguage));

extension StringsX on WidgetRef {
  S get s => watch(stringsProvider);
}

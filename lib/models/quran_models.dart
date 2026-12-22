enum QuranReadMode {
  mushaf('mushaf', 'مود المصحف'),
  ayatList('ayat_list', 'مود الآيات');

  const QuranReadMode(this.id, this.labelAr);
  final String id;
  final String labelAr;

  static QuranReadMode fromId(String? id) => QuranReadMode.values.firstWhere(
        (e) => e.id == id,
        orElse: () => QuranReadMode.mushaf,
      );
}

class Ayah {
  const Ayah({
    required this.globalNumber,
    required this.numberInSurah,
    required this.surahId,
    required this.surahName,
    required this.text,
    required this.normalizedText,
    required this.page,
    required this.juz,
    required this.hizbQuarter,
    required this.hasSajda,
    required this.showBasmalahBefore,
  });

  final int globalNumber;
  final int numberInSurah;
  final int surahId;
  final String surahName;
  final String text;
  final String normalizedText;
  final int page;
  final int juz;
  final int hizbQuarter;
  final bool hasSajda;
  final bool showBasmalahBefore;
}

class Surah {
  const Surah({
    required this.id,
    required this.name,
    required this.englishName,
    required this.revelationTypeAr,
    required this.startPage,
    required this.ayahs,
  });

  final int id;
  final String name;
  final String englishName;
  final String revelationTypeAr;
  final int startPage;
  final List<Ayah> ayahs;
}

class MushafPage {
  const MushafPage({
    required this.pageNumber,
    required this.ayahs,
    required this.primarySurahName,
    required this.primarySurahId,
    required this.juz,
    required this.hizbQuarter,
  });

  final int pageNumber;
  final List<Ayah> ayahs;
  final String primarySurahName;
  final int primarySurahId;
  final int juz;
  final int hizbQuarter;
}

class JuzInfo {
  const JuzInfo({
    required this.number,
    required this.nameAr,
    required this.startPage,
    required this.startSurahName,
    required this.startAyahNumber,
  });

  final int number;
  final String nameAr;
  final int startPage;
  final String startSurahName;
  final int startAyahNumber;
}

class QuranBookmark {
  const QuranBookmark({
    this.surahId = 1,
    this.surahName = 'سُورَةُ ٱلْفَاتِحَةِ',
    this.ayahNumberInSurah = 1,
    this.page = 1,
    this.juz = 1,
    this.hizbQuarter = 1,
    this.snippet = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
  });

  final int surahId;
  final String surahName;
  final int ayahNumberInSurah;
  final int page;
  final int juz;
  final int hizbQuarter;
  final String snippet;

  Map<String, dynamic> toJson() => {
        'surahId': surahId,
        'surahName': surahName,
        'ayahNumberInSurah': ayahNumberInSurah,
        'page': page,
        'juz': juz,
        'hizbQuarter': hizbQuarter,
        'snippet': snippet,
      };

  factory QuranBookmark.fromJson(Map<String, dynamic> json) => QuranBookmark(
        surahId: (json['surahId'] as num?)?.toInt() ?? 1,
        surahName: (json['surahName'] as String?) ?? 'سُورَةُ ٱلْفَاتِحَةِ',
        ayahNumberInSurah: (json['ayahNumberInSurah'] as num?)?.toInt() ?? 1,
        page: (json['page'] as num?)?.toInt() ?? 1,
        juz: (json['juz'] as num?)?.toInt() ?? 1,
        hizbQuarter: (json['hizbQuarter'] as num?)?.toInt() ?? 1,
        snippet:
            (json['snippet'] as String?) ?? 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
      );
}

class KhatmahPlan {
  const KhatmahPlan({
    this.isActive = false,
    this.targetDays = 30,
    this.currentPage = 1,
    this.completedDaysCount = 0,
    this.lastCompletedDayKey = '',
    this.isCompleted = false,
  });

  final bool isActive;
  final int targetDays;
  final int currentPage;
  final int completedDaysCount;
  final String lastCompletedDayKey;
  final bool isCompleted;

  static const int totalPages = 604;

  int get dailyPages => (totalPages / targetDays.clamp(3, 365)).ceil();
  int get todayFromPage => currentPage.clamp(1, totalPages);
  int get todayToPage => (todayFromPage + dailyPages - 1).clamp(1, totalPages);
  double get progressFraction => isCompleted
      ? 1.0
      : ((currentPage - 1).clamp(0, totalPages) / totalPages);
  int get progressPercent => (progressFraction * 100).round().clamp(0, 100);
  int get remainingPages =>
      isCompleted ? 0 : (totalPages - (currentPage - 1)).clamp(0, totalPages);

  bool isTodayDone(String todayKey) =>
      lastCompletedDayKey == todayKey && todayKey.isNotEmpty;

  KhatmahPlan copyWith({
    bool? isActive,
    int? targetDays,
    int? currentPage,
    int? completedDaysCount,
    String? lastCompletedDayKey,
    bool? isCompleted,
  }) =>
      KhatmahPlan(
        isActive: isActive ?? this.isActive,
        targetDays: targetDays ?? this.targetDays,
        currentPage: currentPage ?? this.currentPage,
        completedDaysCount: completedDaysCount ?? this.completedDaysCount,
        lastCompletedDayKey: lastCompletedDayKey ?? this.lastCompletedDayKey,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  Map<String, dynamic> toJson() => {
        'isActive': isActive,
        'targetDays': targetDays,
        'currentPage': currentPage,
        'completedDaysCount': completedDaysCount,
        'lastCompletedDayKey': lastCompletedDayKey,
        'isCompleted': isCompleted,
      };

  factory KhatmahPlan.fromJson(Map<String, dynamic> json) => KhatmahPlan(
        isActive: (json['isActive'] as bool?) ?? false,
        targetDays: (json['targetDays'] as num?)?.toInt() ?? 30,
        currentPage: (json['currentPage'] as num?)?.toInt() ?? 1,
        completedDaysCount: (json['completedDaysCount'] as num?)?.toInt() ?? 0,
        lastCompletedDayKey: (json['lastCompletedDayKey'] as String?) ?? '',
        isCompleted: (json['isCompleted'] as bool?) ?? false,
      );
}

String toArabicDigits(Object value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((ch) {
    final code = ch.codeUnitAt(0);
    if (code >= 48 && code <= 57) return digits[code - 48];
    return ch;
  }).join();
}

String normalizeArabicForSearch(String input) {
  final sb = StringBuffer();
  for (final code in input.runes) {
    if ((code >= 0x0610 && code <= 0x061A) ||
        (code >= 0x064B && code <= 0x065F) ||
        code == 0x0670 ||
        (code >= 0x06D6 && code <= 0x06ED) ||
        code == 0x0640 ||
        code == 0xFEFF) {
      continue;
    }
    final ch = String.fromCharCode(code);
    switch (ch) {
      case 'ٱ':
      case 'أ':
      case 'إ':
      case 'آ':
        sb.write('ا');
        break;
      case 'ى':
        sb.write('ي');
        break;
      case 'ة':
        sb.write('ه');
        break;
      default:
        sb.write(ch);
    }
  }
  return sb.toString();
}

String formatHizbRub(int hizbQuarter) {
  final safe = hizbQuarter.clamp(1, 240);
  final hizb = ((safe - 1) ~/ 4) + 1;
  final rub = ((safe - 1) % 4) + 1;
  return 'الحزب ${toArabicDigits(hizb)} • الربع ${toArabicDigits(rub)}';
}

const List<String> juzNamesAr = [
  'آلم',
  'سيقول',
  'تلك الرسل',
  'لن تنالوا',
  'والمحصنات',
  'لا يحب الله',
  'وإذا سمعوا',
  'ولو أننا',
  'قال الملأ',
  'واعلموا',
  'يعتذرون',
  'وما من دابة',
  'وما أبرئ',
  'ربما',
  'سبحان الذي',
  'قال ألم',
  'اقترب',
  'قد أفلح',
  'وقال الذين',
  'أمن خلق',
  'اتل ما أوحي',
  'ومن يقنت',
  'وما لي',
  'فمن أظلم',
  'إليه يرد',
  'حم',
  'قال فما خطبكم',
  'قد سمع الله',
  'تبارك الذي',
  'عم يتساءلون',
];

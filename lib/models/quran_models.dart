import 'package:flutter/material.dart';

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

enum QuranFontWeight {
  normal('normal', 'عادي', 0.0, FontWeight.w400),
  medium('medium', 'متوسط', 0.014, FontWeight.w500),
  bold('bold', 'عريض', 0.026, FontWeight.w600),
  heavy('heavy', 'سميك', 0.038, FontWeight.w700);

  const QuranFontWeight(this.id, this.labelAr, this.strokeRatio, this.fontWeight);
  final String id;
  final String labelAr;
  final double strokeRatio;
  final FontWeight fontWeight;

  static QuranFontWeight fromId(String? id) => QuranFontWeight.values.firstWhere(
        (e) => e.id == id,
        orElse: () => QuranFontWeight.normal,
      );
}

enum BookmarkSlot {
  wird('wird', 'علامة الورد', 'الورد', 'موضع ورد الختمة اليومي'),
  reading('reading', 'علامة القراءة', 'القراءة', 'آخر موضع تلاوة عامة'),
  memorization('memorization', 'علامة المراجعة', 'المراجعة', 'موضع الحفظ والمراجعة');

  const BookmarkSlot(this.id, this.labelAr, this.shortLabelAr, this.descriptionAr);
  final String id;
  final String labelAr;
  final String shortLabelAr;
  final String descriptionAr;

  static BookmarkSlot fromId(String? id) => BookmarkSlot.values.firstWhere(
        (e) => e.id == id,
        orElse: () => BookmarkSlot.reading,
      );
}

class MultiBookmarksState {
  const MultiBookmarksState({
    this.reading = const QuranBookmark(),
    this.wird,
    this.memorization,
  });

  final QuranBookmark reading;
  final QuranBookmark? wird;
  final QuranBookmark? memorization;

  QuranBookmark? get(BookmarkSlot slot) {
    switch (slot) {
      case BookmarkSlot.reading:
        return reading;
      case BookmarkSlot.wird:
        return wird;
      case BookmarkSlot.memorization:
        return memorization;
    }
  }

  MultiBookmarksState withSlot(BookmarkSlot slot, QuranBookmark? b) {
    switch (slot) {
      case BookmarkSlot.reading:
        return MultiBookmarksState(
          reading: b ?? reading,
          wird: wird,
          memorization: memorization,
        );
      case BookmarkSlot.wird:
        return MultiBookmarksState(
          reading: reading,
          wird: b,
          memorization: memorization,
        );
      case BookmarkSlot.memorization:
        return MultiBookmarksState(
          reading: reading,
          wird: wird,
          memorization: b,
        );
    }
  }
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
  static const int totalQuarters = 240;

  int get dailyPages => (totalPages / targetDays.clamp(3, 365)).ceil();
  int get dailyQuarters =>
      (totalQuarters / targetDays.clamp(3, 365)).round().clamp(1, 240);
  int get todayFromPage => currentPage.clamp(1, totalPages);
  int get todayToPage => (todayFromPage + dailyPages - 1).clamp(1, totalPages);
  double get progressFraction =>
      isCompleted ? 1.0 : ((currentPage - 1).clamp(0, totalPages) / totalPages);
  int get progressPercent => (progressFraction * 100).round().clamp(0, 100);
  int get remainingPages =>
      isCompleted ? 0 : (totalPages - (currentPage - 1)).clamp(0, totalPages);

  String get dailyQuartersLabelAr {
    final q = dailyQuarters;
    final hizb = q ~/ 4;
    final rem = q % 4;
    if (hizb > 0 && rem == 0) {
      if (hizb == 1) return 'حزب واحد (٤ أرباع)';
      if (hizb == 2) return 'جزء كامل (٨ أرباع)';
      return '${toArabicDigits(hizb)} أحزاب (${toArabicDigits(q)} أرباع)';
    }
    if (q == 1) return 'ربع حزب واحد';
    if (q == 2) return 'نصف حزب (ربعان)';
    return '${toArabicDigits(q)} أرباع يومياً';
  }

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

enum TafsirBook {
  ibnKathir('ar-tafsir-ibn-kathir', 'ابن كثير', 'الإمام إسماعيل بن كثير', 'تفسير القرآن العظيم'),
  saadi('ar-tafseer-al-saddi', 'السعدي', 'الشيخ عبد الرحمن السعدي', 'تيسير الكريم الرحمن'),
  muyassar('ar-tafsir-muyassar', 'الميسر', 'مجمع الملك فهد بالمدينة', 'التفسير الميسر'),
  qurtubi('ar-tafseer-al-qurtubi', 'القرطبي', 'الإمام شمس الدين القرطبي', 'الجامع لأحكام القرآن'),
  tabari('ar-tafseer-al-tabari', 'الطبري', 'الإمام ابن جرير الطبري', 'جامع البيان عن تأويل آي القرآن'),
  baghawi('ar-tafsir-al-baghawi', 'البغوي', 'الإمام الحسين البغوي', 'معالم التنزيل');

  const TafsirBook(this.slug, this.titleAr, this.scholarAr, this.subtitleAr);
  final String slug;
  final String titleAr;
  final String scholarAr;
  final String subtitleAr;
}

class OfflineReciter {
  const OfflineReciter({
    required this.id,
    required this.nameAr,
    required this.styleAr,
    required this.mp3QuranServerBase,
    this.everyAyahFolder = '',
    this.alQuranCloudEdition = '',
  });

  final String id;
  final String nameAr;
  final String styleAr;
  final String mp3QuranServerBase;
  final String everyAyahFolder;
  final String alQuranCloudEdition;

  String buildSurahStreamUrl(int surahId) {
    final padded = surahId.clamp(1, 114).toString().padLeft(3, '0');
    return '$mp3QuranServerBase/$padded.mp3';
  }

  List<String> buildSurahDownloadUrls(int surahId) {
    final padded = surahId.clamp(1, 114).toString().padLeft(3, '0');
    return [
      '$mp3QuranServerBase/$padded.mp3',
      if (alQuranCloudEdition.isNotEmpty)
        'https://cdn.islamic.network/quran/audio-surah/128/$alQuranCloudEdition/$surahId.mp3',
    ];
  }

  String? buildAyahUrl(int surahId, int ayahNumber) {
    if (everyAyahFolder.isEmpty) return null;
    final s = surahId.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$everyAyahFolder/$s$a.mp3';
  }

  String? buildAyahBackupUrl(int globalAyahNumber) {
    if (alQuranCloudEdition.isEmpty) return null;
    return 'https://cdn.islamic.network/quran/audio/128/$alQuranCloudEdition/$globalAyahNumber.mp3';
  }
}

const List<OfflineReciter> offlineReciters = [
  OfflineReciter(
    id: 'alafasy',
    nameAr: 'مشاري راشد العفاسي',
    styleAr: 'مرتل • جودة عالية',
    mp3QuranServerBase: 'https://cdn.mp3quran.net/audio/mishary-alafasy/r1',
    everyAyahFolder: 'Alafasy_128kbps',
    alQuranCloudEdition: 'ar.alafasy',
  ),
  OfflineReciter(
    id: 'husary',
    nameAr: 'محمود خليل الحصري',
    styleAr: 'مرتل • المصحف المعلم',
    mp3QuranServerBase: 'https://cdn.mp3quran.net/audio/mahmoud-husary/r1',
    everyAyahFolder: 'Husary_128kbps',
    alQuranCloudEdition: 'ar.husary',
  ),
  OfflineReciter(
    id: 'minshawi',
    nameAr: 'محمد صديق المنشاوي',
    styleAr: 'مرتل • خاشع',
    mp3QuranServerBase: 'https://cdn.mp3quran.net/audio/muhammad-minshawi/r1',
    everyAyahFolder: 'Minshawy_Murattal_128kbps',
    alQuranCloudEdition: 'ar.minshawi',
  ),
  OfflineReciter(
    id: 'abdulbasit',
    nameAr: 'عبد الباسط عبد الصمد',
    styleAr: 'مرتل • التلاوة المصرية',
    mp3QuranServerBase: 'https://cdn.mp3quran.net/audio/abdulbasit-abdulsamad/r3',
    everyAyahFolder: 'Abdul_Basit_Murattal_192kbps',
    alQuranCloudEdition: 'ar.abdulbasitmurattal',
  ),
  OfflineReciter(
    id: 'dosari',
    nameAr: 'ياسر الدوسري',
    styleAr: 'مرتل • المسجد الحرام',
    mp3QuranServerBase: 'https://cdn.mp3quran.net/audio/yasser-dosari/r1',
    everyAyahFolder: 'Yasser_Ad-Dussary_128kbps',
  ),
  OfflineReciter(
    id: 'qatami',
    nameAr: 'ناصر القطامي',
    styleAr: 'مرتل • تلاوة ندية',
    mp3QuranServerBase: 'https://cdn.mp3quran.net/audio/nasser-qatami/r1',
    everyAyahFolder: 'Nasser_Alqatami_128kbps',
  ),
  OfflineReciter(
    id: 'ajmy',
    nameAr: 'أحمد بن علي العجمي',
    styleAr: 'مرتل • حفص عن عاصم',
    mp3QuranServerBase: 'https://cdn.mp3quran.net/audio/ahmad-ajmi/r1',
    everyAyahFolder: 'ahmed_ibn_ali_al_ajamy_128kbps',
  ),
  OfflineReciter(
    id: 'hatem_waer',
    nameAr: 'حاتم فريد الواعر',
    styleAr: 'مرتل • حفص عن عاصم',
    mp3QuranServerBase: 'https://cdn.mp3quran.net/audio/hatem-waer/r1',
  ),
  OfflineReciter(
    id: 'hassan_saleh',
    nameAr: 'حسن صالح',
    styleAr: 'مرتل • حفص عن عاصم',
    mp3QuranServerBase: 'https://cdn.mp3quran.net/audio/hassan-saleh/r1',
  ),
];

class DailyInspirationItem {
  const DailyInspirationItem({
    required this.isQuran,
    required this.titleAr,
    required this.mainTextAr,
    required this.sourceAr,
    required this.subNoteAr,
    this.pageNumber = 1,
  });

  final bool isQuran;
  final String titleAr;
  final String mainTextAr;
  final String sourceAr;
  final String subNoteAr;
  final int pageNumber;
}

const List<DailyInspirationItem> dailyInspirations = [
  DailyInspirationItem(
    isQuran: true,
    titleAr: 'إشراقة قرآنية',
    mainTextAr: 'أَلَا بِذِكْرِ ٱللَّهِ تَطْمَئِنُّ ٱلْقُلُوبُ',
    sourceAr: 'سورة الرعد • آية ٢٨',
    subNoteAr: 'طمأنينة القلب وسكونه لا تكون إلا بالذكر وتلاوة كتاب الله',
    pageNumber: 252,
  ),
  DailyInspirationItem(
    isQuran: false,
    titleAr: 'هدي نبوي',
    mainTextAr: 'أَحَبُّ الأعمالِ إلى اللهِ أدْوَمُها وإن قَلَّ',
    sourceAr: 'متفق عليه • البخاري ومسلم',
    subNoteAr: 'قليل دائم في الورد والذكر خير من كثير منقطع',
  ),
  DailyInspirationItem(
    isQuran: true,
    titleAr: 'إشراقة قرآنية',
    mainTextAr: 'فَإِنَّ مَعَ ٱلْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ ٱلْعُسْرِ يُسْرًا',
    sourceAr: 'سورة الشرح • آية ٥ - ٦',
    subNoteAr: 'لن يغلب عسرٌ يسرين؛ فثق بوعد الله وفرجه القريب',
    pageNumber: 596,
  ),
  DailyInspirationItem(
    isQuran: false,
    titleAr: 'هدي نبوي',
    mainTextAr:
        'مَن سَلَكَ طَرِيقًا يَلْتَمِسُ فيه عِلْمًا، سَهَّلَ اللَّهُ له به طَرِيقًا إلى الجَنَّةِ',
    sourceAr: 'رواه مسلم • عن أبي هريرة',
    subNoteAr: 'طلب العلم الشرعي وقراءة التفاسير والحديث من أعظم القربات',
  ),
  DailyInspirationItem(
    isQuran: true,
    titleAr: 'إشراقة قرآنية',
    mainTextAr: 'وَمَن يَتَوَكَّلْ عَلَى ٱللَّهِ فَهُوَ حَسْبُهُۥٓ',
    sourceAr: 'سورة الطلاق • آية ٣',
    subNoteAr: 'من اعتمد بقلبه على الله كفاه همّ الدنيا والآخرة',
    pageNumber: 558,
  ),
  DailyInspirationItem(
    isQuran: false,
    titleAr: 'هدي نبوي',
    mainTextAr: 'الكَلِمَةُ الطَّيِّبَةُ صَدَقَةٌ',
    sourceAr: 'متفق عليه • البخاري ومسلم',
    subNoteAr: 'أجمل الصدقات ما كان قريباً من القلب: ذكرٌ ودعاءٌ وبسمة',
  ),
  DailyInspirationItem(
    isQuran: true,
    titleAr: 'إشراقة قرآنية',
    mainTextAr: 'فَٱذْكُرُونِىٓ أَذْكُرْكُمْ وَٱشْكُرُوا۟ لِى وَلَا تَكْفُرُونِ',
    sourceAr: 'سورة البقرة • آية ١٥٢',
    subNoteAr: 'أعظم شرف للعبد أن يذكره ربه في الملأ الأعلى',
    pageNumber: 23,
  ),
];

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
  final rubLabel = switch (rub) {
    1 => 'الربع الأول',
    2 => 'النصف',
    3 => 'ثلاثة أرباع',
    _ => 'الربع الرابع',
  };
  return 'الحزب ${toArabicDigits(hizb)} • $rubLabel';
}

const List<String> _juzOrdinalsAr = [
  'الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس',
  'السادس', 'السابع', 'الثامن', 'التاسع', 'العاشر',
  'الحادي عشر', 'الثاني عشر', 'الثالث عشر', 'الرابع عشر', 'الخامس عشر',
  'السادس عشر', 'السابع عشر', 'الثامن عشر', 'التاسع عشر', 'العشرون',
  'الحادي والعشرون', 'الثاني والعشرون', 'الثالث والعشرون', 'الرابع والعشرون', 'الخامس والعشرون',
  'السادس والعشرون', 'السابع والعشرون', 'الثامن والعشرون', 'التاسع والعشرون', 'الثلاثون',
];

String formatJuzOrdinalAr(int juz) => 'الجزء ${_juzOrdinalsAr[(juz.clamp(1, 30)) - 1]}';

String formatSurahHeaderCornerName(String surahName) {
  final trimmed = surahName.trim();
  for (final prefix in ['سُورَةُ ', 'سورة ', 'سُورَة ']) {
    if (trimmed.startsWith(prefix)) {
      final rest = trimmed.substring(prefix.length).trim();
      if (rest.isNotEmpty) return rest;
    }
  }
  return trimmed;
}

/// Exact ligature glyph pair used by `sura_names.ttf` to render authentic calligraphic surah names.
String? surahCalligraphyGlyph(int surahId) {
  if (surahId < 1 || surahId > 114) return null;
  final hundreds = surahId ~/ 100;
  final tens = (surahId ~/ 10) % 10;
  final ones = surahId % 10;
  final codePoint = 0xE000 | (hundreds << 8) | (tens << 4) | ones;
  return '\uE000${String.fromCharCode(codePoint)}';
}

const List<String> juzNamesAr = [
  'آلم', 'سيقول', 'تلك الرسل', 'لن تنالوا', 'والمحصنات',
  'لا يحب الله', 'وإذا سمعوا', 'ولو أننا', 'قال الملأ', 'واعلموا',
  'يعتذرون', 'وما من دابة', 'وما أبرئ', 'ربما', 'سبحان الذي',
  'قال ألم', 'اقترب', 'قد أفلح', 'وقال الذين', 'أمن خلق',
  'اتل ما أوحي', 'ومن يقنت', 'وما لي', 'فمن أظلم', 'إليه يرد',
  'حم', 'قال فما خطبكم', 'قد سمع الله', 'تبارك الذي', 'عم يتساءلون',
];

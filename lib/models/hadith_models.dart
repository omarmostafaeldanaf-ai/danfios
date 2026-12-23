import 'quran_models.dart';

enum HadithCollection {
  all('all', 'الكل', 'جميع المحدثين والكتب', null),
  bukhari('bukhari', 'صحيح البخاري', 'الإمام محمد بن إسماعيل البخاري', 'ara-bukhari'),
  muslim('muslim', 'صحيح مسلم', 'الإمام مسلم بن الحجاج النيسابوري', 'ara-muslim'),
  abudawud('abudawud', 'سنن أبي داود', 'الإمام أبو داود السجستاني', 'ara-abudawud'),
  tirmidhi('tirmidhi', 'جامع الترمذي', 'الإمام أبو عيسى الترمذي', 'ara-tirmidhi'),
  nasai('nasai', 'سنن النسائي', 'الإمام أحمد بن شعيب النسائي', 'ara-nasai'),
  ibnmajah('ibnmajah', 'سنن ابن ماجه', 'الإمام ابن ماجه القزويني', 'ara-ibnmajah'),
  malik('malik', 'موطأ مالك', 'الإمام مالك بن أنس', 'ara-malik'),
  ahmad('ahmad', 'مسند أحمد', 'الإمام أحمد بن حنبل', null),
  nawawi('nawawi', 'الأربعون النووية', 'الإمام يحيى بن شرف النووي', 'ara-nawawi'),
  qudsi('qudsi', 'الأحاديث القدسية', 'جمع من الصحاح والسنن', 'ara-qudsi'),
  hadeethenc('hadeethenc', 'موسوعة الشروح', 'موسوعة الأحاديث النبوية', null);

  const HadithCollection(
    this.id,
    this.titleAr,
    this.compilerAr,
    this.cdnEditionSlug,
  );

  final String id;
  final String titleAr;
  final String compilerAr;
  final String? cdnEditionSlug;
}

enum HadithAuthenticity {
  sahih('صحيح'),
  hasan('حسن'),
  daif('ضعيف'),
  unknown('مخرّج');

  const HadithAuthenticity(this.labelAr);
  final String labelAr;
}

class HadithNarration {
  const HadithNarration({
    required this.id,
    required this.collectionId,
    required this.bookNameAr,
    required this.compilerAr,
    this.chapterTitleAr = '',
    this.hadithNumber = '',
    this.companionNarratorAr = '',
    this.isnadChainAr = '',
    required this.matnAr,
    this.rulingAr = '',
    this.rulingScholarAr = '',
    this.authenticity = HadithAuthenticity.unknown,
    this.explanationAr = '',
    this.benefitsAr = const [],
    this.wordMeaningsAr = const [],
    this.externalDetailId,
  });

  final String id;
  final String collectionId;
  final String bookNameAr;
  final String compilerAr;
  final String chapterTitleAr;
  final String hadithNumber;
  final String companionNarratorAr;
  final String isnadChainAr;
  final String matnAr;
  final String rulingAr;
  final String rulingScholarAr;
  final HadithAuthenticity authenticity;
  final String explanationAr;
  final List<String> benefitsAr;
  final List<(String, String)> wordMeaningsAr;
  final String? externalDetailId;

  HadithNarration copyWith({
    String? bookNameAr,
    String? rulingAr,
    HadithAuthenticity? authenticity,
    String? explanationAr,
    List<String>? benefitsAr,
    List<(String, String)>? wordMeaningsAr,
  }) =>
      HadithNarration(
        id: id,
        collectionId: collectionId,
        bookNameAr: bookNameAr ?? this.bookNameAr,
        compilerAr: compilerAr,
        chapterTitleAr: chapterTitleAr,
        hadithNumber: hadithNumber,
        companionNarratorAr: companionNarratorAr,
        isnadChainAr: isnadChainAr,
        matnAr: matnAr,
        rulingAr: rulingAr ?? this.rulingAr,
        rulingScholarAr: rulingScholarAr,
        authenticity: authenticity ?? this.authenticity,
        explanationAr: explanationAr ?? this.explanationAr,
        benefitsAr: benefitsAr ?? this.benefitsAr,
        wordMeaningsAr: wordMeaningsAr ?? this.wordMeaningsAr,
        externalDetailId: externalDetailId,
      );
}

class HadithCluster {
  HadithCluster({
    required this.id,
    required this.titleAr,
    required this.coreMatnAr,
    required this.topicAr,
    required this.explanationAr,
    this.benefitsAr = const [],
    this.wordMeaningsAr = const [],
    required this.narrations,
    this.externalHadeethEncId,
  });

  final String id;
  final String titleAr;
  final String coreMatnAr;
  final String topicAr;
  final String explanationAr;
  final List<String> benefitsAr;
  final List<(String, String)> wordMeaningsAr;
  final List<HadithNarration> narrations;
  final String? externalHadeethEncId;

  String? _cachedNormSearch;
  String get normalizedSearchText {
    if (_cachedNormSearch != null) return _cachedNormSearch!;
    final sb = StringBuffer()
      ..write(normalizeArabicForSearch(titleAr))
      ..write(' ')
      ..write(normalizeArabicForSearch(coreMatnAr))
      ..write(' ')
      ..write(normalizeArabicForSearch(topicAr))
      ..write(' ')
      ..write(normalizeArabicForSearch(explanationAr))
      ..write(' ');
    for (final n in narrations) {
      sb
        ..write(normalizeArabicForSearch(n.bookNameAr))
        ..write(' ')
        ..write(normalizeArabicForSearch(n.compilerAr))
        ..write(' ')
        ..write(normalizeArabicForSearch(n.companionNarratorAr))
        ..write(' ')
        ..write(normalizeArabicForSearch(n.isnadChainAr))
        ..write(' ')
        ..write(normalizeArabicForSearch(n.matnAr))
        ..write(' ')
        ..write(normalizeArabicForSearch(n.rulingAr))
        ..write(' ')
        ..write(n.hadithNumber)
        ..write(' ');
    }
    _cachedNormSearch = sb.toString();
    return _cachedNormSearch!;
  }

  HadithAuthenticity get primaryAuthenticity =>
      narrations.isNotEmpty ? narrations.first.authenticity : HadithAuthenticity.unknown;

  HadithCluster copyWith({
    String? coreMatnAr,
    String? explanationAr,
    List<String>? benefitsAr,
    List<(String, String)>? wordMeaningsAr,
    List<HadithNarration>? narrations,
    String? externalHadeethEncId,
  }) =>
      HadithCluster(
        id: id,
        titleAr: titleAr,
        coreMatnAr: coreMatnAr ?? this.coreMatnAr,
        topicAr: topicAr,
        explanationAr: explanationAr ?? this.explanationAr,
        benefitsAr: benefitsAr ?? this.benefitsAr,
        wordMeaningsAr: wordMeaningsAr ?? this.wordMeaningsAr,
        narrations: narrations ?? this.narrations,
        externalHadeethEncId: externalHadeethEncId ?? this.externalHadeethEncId,
      );
}

HadithAuthenticity classifyHadithAuthenticity(String rulingText) {
  final norm = normalizeArabicForSearch(rulingText).toLowerCase();
  if (norm.contains('صحيح') || norm.contains('متفق عليه') || norm.contains('sahih')) {
    return HadithAuthenticity.sahih;
  }
  if (norm.contains('حسن') || norm.contains('hasan')) {
    return HadithAuthenticity.hasan;
  }
  if (norm.contains('ضعيف') ||
      norm.contains('منكر') ||
      norm.contains('موضوع') ||
      norm.contains('daif') ||
      norm.contains("da'if")) {
    return HadithAuthenticity.daif;
  }
  return HadithAuthenticity.unknown;
}

(String, String) splitSanadAndMatn(String rawText) {
  final clean = rawText.replaceAll('\u200F', '').replaceAll(r'\"', '"').trim();
  final quoteIdx = clean.indexOf(RegExp(r'[«"]'));
  if (quoteIdx > 12) {
    final sanad = clean.substring(0, quoteIdx).trim();
    final matn = clean
        .substring(quoteIdx)
        .trim()
        .replaceAll(RegExp(r'^[«"]+|[»"]+$'), '');
    if (matn.length > 10) return (sanad, matn);
  }
  const markers = ['يَقُولُ ', 'يقول ', 'قَالَ ', 'قال ', 'صلى الله عليه وسلم '];
  for (final marker in markers) {
    final idx = clean.lastIndexOf(marker);
    if (idx >= 15 && idx < clean.length - 18) {
      final splitAt = idx + marker.length;
      final sanad = clean.substring(0, splitAt).trim();
      final matn = clean
          .substring(splitAt)
          .trim()
          .replaceAll(RegExp(r'^[«"]+|[»"]+$'), '');
      if (matn.length > 12) return (sanad, matn);
    }
  }
  return ('', clean);
}

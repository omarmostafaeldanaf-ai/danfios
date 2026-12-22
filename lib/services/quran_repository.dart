import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';

class QuranSearchResults {
  const QuranSearchResults({required this.surahs, required this.ayahs});
  final List<Surah> surahs;
  final List<Ayah> ayahs;
}

class QuranRepository {
  List<Surah> _surahs = [];
  Map<int, MushafPage> _pages = {};
  List<JuzInfo> _juzList = [];
  List<Ayah> _allAyahs = [];
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<Surah> get surahs => _surahs;
  List<JuzInfo> get juzList => _juzList;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    final jsonStr = await rootBundle.loadString('assets/data/quran_uthmani.json');
    final Map<String, dynamic> root = jsonDecode(jsonStr) as Map<String, dynamic>;
    final List<dynamic> surahsArr = root['surahs'] as List<dynamic>;

    final surahsList = <Surah>[];
    final allAyahsList = <Ayah>[];
    final pageMap = <int, List<Ayah>>{};
    final juzFirstAyah = <int, Ayah>{};

    for (final sRaw in surahsArr) {
      final sObj = sRaw as Map<String, dynamic>;
      final sId = (sObj['id'] as num).toInt();
      final sName = sObj['name'] as String;
      final sEn = sObj['en'] as String;
      final sType = sObj['type'] as String;
      final ayahsArr = sObj['ayahs'] as List<dynamic>;
      final sAyahs = <Ayah>[];

      for (final aRaw in ayahsArr) {
        final aObj = aRaw as Map<String, dynamic>;
        final text = aObj['t'] as String;
        final page = (aObj['p'] as num).toInt();
        final juz = (aObj['j'] as num).toInt();
        final ayah = Ayah(
          globalNumber: (aObj['g'] as num).toInt(),
          numberInSurah: (aObj['n'] as num).toInt(),
          surahId: sId,
          surahName: sName,
          text: text,
          normalizedText: normalizeArabicForSearch(text),
          page: page,
          juz: juz,
          hizbQuarter: (aObj['h'] as num).toInt(),
          hasSajda: (aObj['s'] as bool?) ?? false,
          showBasmalahBefore: (aObj['b'] as bool?) ?? false,
        );
        sAyahs.add(ayah);
        allAyahsList.add(ayah);
        pageMap.putIfAbsent(page, () => []).add(ayah);
        juzFirstAyah.putIfAbsent(juz, () => ayah);
      }

      surahsList.add(
        Surah(
          id: sId,
          name: sName,
          englishName: sEn,
          revelationTypeAr: sType,
          startPage: sAyahs.isNotEmpty ? sAyahs.first.page : 1,
          ayahs: sAyahs,
        ),
      );
    }

    final pagesOut = <int, MushafPage>{};
    for (final entry in pageMap.entries) {
      final first = entry.value.first;
      pagesOut[entry.key] = MushafPage(
        pageNumber: entry.key,
        ayahs: entry.value,
        primarySurahName: first.surahName,
        primarySurahId: first.surahId,
        juz: first.juz,
        hizbQuarter: first.hizbQuarter,
      );
    }

    final juzOut = List<JuzInfo>.generate(30, (idx) {
      final juzNum = idx + 1;
      final first = juzFirstAyah[juzNum];
      return JuzInfo(
        number: juzNum,
        nameAr: juzNamesAr[idx],
        startPage: first?.page ?? 1,
        startSurahName: first?.surahName ?? '',
        startAyahNumber: first?.numberInSurah ?? 1,
      );
    });

    _surahs = surahsList;
    _allAyahs = allAyahsList;
    _pages = pagesOut;
    _juzList = juzOut;
    _loaded = true;
  }

  MushafPage? getPage(int pageNumber) => _pages[pageNumber.clamp(1, 604)];

  Surah? getSurah(int surahId) {
    for (final s in _surahs) {
      if (s.id == surahId) return s;
    }
    return null;
  }

  QuranSearchResults search(String query) {
    final normalized = normalizeArabicForSearch(query.trim());
    if (normalized.isEmpty) {
      return const QuranSearchResults(surahs: [], ayahs: []);
    }
    final matchingSurahs = _surahs
        .where((s) =>
            normalizeArabicForSearch(s.name).contains(normalized) ||
            s.englishName.toLowerCase().contains(query.trim().toLowerCase()))
        .toList();
    final matchingAyahs = _allAyahs
        .where((a) => a.normalizedText.contains(normalized))
        .take(50)
        .toList();
    return QuranSearchResults(surahs: matchingSurahs, ayahs: matchingAyahs);
  }
}

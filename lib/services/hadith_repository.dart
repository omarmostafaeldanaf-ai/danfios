import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/hadith_models.dart';
import '../models/hadith_seed_catalog.dart';
import '../models/quran_models.dart';

class HadithSearchState {
  const HadithSearchState({
    this.clusters = const [],
    this.statusNoteAr = '',
    this.isLoadingRemote = false,
  });

  final List<HadithCluster> clusters;
  final String statusNoteAr;
  final bool isLoadingRemote;
}

class HadithRepository {
  static const int _maxUiClusters = 50;

  Directory? _cacheDir;
  final Map<String, List<HadithNarration>> _editionMem = {};
  final Map<String, HadithCluster> _detailMem = {};
  final Map<String, List<HadithNarration>> _dorarCache = {};
  List<HadithCluster>? _hadeethEncTop;

  Future<Directory> _ensureDir() async {
    if (_cacheDir != null) return _cacheDir!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/hadith_cache');
    if (!await dir.exists()) await dir.create(recursive: true);
    _cacheDir = dir;
    return dir;
  }

  List<HadithCluster> getInstantBrowse(HadithCollection col) {
    final seed = _filterSeed(col);
    final slug = col.cdnEditionSlug;
    final cached = slug != null ? _editionMem[slug] : null;
    if (cached != null && cached.isNotEmpty) {
      return _merge(
        seed,
        cached.take(40).map(_narrationToCluster).toList(),
      ).take(_maxUiClusters).toList();
    }
    return seed;
  }

  Future<HadithSearchState> browseRemote(HadithCollection col) async {
    final instant = getInstantBrowse(col);
    if (col == HadithCollection.all || col == HadithCollection.hadeethenc) {
      final enc = await _fetchHadeethEncList(
        perPage: col == HadithCollection.hadeethenc ? 40 : 24,
      );
      if (enc.isNotEmpty) {
        final merged = _merge(instant, enc).take(_maxUiClusters).toList();
        return HadithSearchState(
          clusters: merged,
          statusNoteAr: col == HadithCollection.all
              ? 'متاح ${merged.length} موضوعاً حديثياً مع الروايات والشروح — ابحث عبر الكتب التسعة والدرر السنية'
              : 'موسوعة الأحاديث النبوية المشروحة',
        );
      }
      return HadithSearchState(
        clusters: instant,
        statusNoteAr:
            'أبرز الأحاديث الجامعة من الأمهات التسع — اكتب كلمة للبحث الشامل',
      );
    }

    if (col.cdnEditionSlug != null) {
      final entries = await _getOrDownloadEdition(col);
      if (entries.isNotEmpty) {
        final merged = _merge(
          instant,
          entries.take(40).map(_narrationToCluster).toList(),
        ).take(_maxUiClusters).toList();
        return HadithSearchState(
          clusters: merged,
          statusNoteAr:
              '${col.titleAr}: تم تحميل ${toArabicDigits(entries.length)} حديث للبحث والتصفح الفوري',
        );
      }
    }

    return HadithSearchState(
      clusters: instant,
      statusNoteAr: 'عرض المختارات الموثقة من ${col.titleAr}',
    );
  }

  List<HadithCluster> searchLocalInstant(String query, HadithCollection col) {
    final trimmed = query.trim();
    if (trimmed.length < 2) return getInstantBrowse(col);
    final tokens = _tokenize(trimmed);
    final seedHits = _filterSeed(col)
        .where((c) => tokens.every((t) => c.normalizedSearchText.contains(t)))
        .toList();
    final cachedHits = <HadithNarration>[];
    final sources = col == HadithCollection.all
        ? _editionMem.values
        : (col.cdnEditionSlug != null && _editionMem[col.cdnEditionSlug] != null
            ? [_editionMem[col.cdnEditionSlug]!]
            : <List<HadithNarration>>[]);
    for (final list in sources) {
      for (final n in list) {
        final hay = normalizeArabicForSearch('${n.matnAr} ${n.isnadChainAr} ${n.hadithNumber}');
        if (tokens.every((t) => hay.contains(t))) {
          cachedHits.add(n);
          if (cachedHits.length >= 30) break;
        }
      }
      if (cachedHits.length >= 30) break;
    }
    return _merge(seedHits, cachedHits.map(_narrationToCluster).toList())
        .take(_maxUiClusters)
        .toList();
  }

  Future<HadithSearchState> searchRemote(
    String query,
    HadithCollection col,
  ) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      return browseRemote(col);
    }
    final tokens = _tokenize(trimmed);
    final seedHits = _filterSeed(col)
        .where((c) => tokens.every((t) => c.normalizedSearchText.contains(t)))
        .toList();

    final dorarFuture =
        (col == HadithCollection.all || col == HadithCollection.hadeethenc)
            ? _searchDorarApi(trimmed)
            : Future.value(<HadithNarration>[]);

    final bookFuture = (col != HadithCollection.all &&
            col != HadithCollection.hadeethenc &&
            col.cdnEditionSlug != null)
        ? _getOrDownloadEdition(col).then((list) => list
            .where((n) {
              final hay = normalizeArabicForSearch(
                  '${n.matnAr} ${n.isnadChainAr} ${n.chapterTitleAr} ${n.hadithNumber}');
              return tokens.every((t) => hay.contains(t));
            })
            .take(35)
            .toList())
        : Future.value(<HadithNarration>[]);

    final results = await Future.wait([dorarFuture, bookFuture]);
    final extraNarrations = [...results[0], ...results[1]];
    final extraClusters = extraNarrations.map(_narrationToCluster).toList();
    final encMatches = (_hadeethEncTop ?? [])
        .where((c) => tokens.every((t) => c.normalizedSearchText.contains(t)))
        .take(15)
        .toList();

    final merged =
        _merge(seedHits, [...encMatches, ...extraClusters]).take(_maxUiClusters).toList();

    return HadithSearchState(
      clusters: merged,
      statusNoteAr: merged.isEmpty
          ? 'لم يتم العثور على حديث مطابق للبحث «$trimmed»'
          : 'تم العثور على ${toArabicDigits(merged.length)} حديثاً عبر البحث الشامل',
    );
  }

  Future<HadithCluster> enrichClusterDetail(HadithCluster cluster) async {
    final extId = cluster.externalHadeethEncId;
    if (extId == null || extId.isEmpty) return cluster;
    final mem = _detailMem[extId];
    if (mem != null) return mem;

    try {
      final resp = await http
          .get(Uri.parse(
              'https://hadeethenc.com/api/v1/hadeeths/one/?language=ar&id=$extId'))
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode == 200) {
        final obj = jsonDecode(resp.body) as Map<String, dynamic>;
        final explanation = _stripHtml((obj['explanation'] as String?) ?? '');
        final attribution = _stripHtml((obj['attribution'] as String?) ?? '');
        final grade = _stripHtml((obj['grade'] as String?) ?? '');
        final matn = _stripHtml((obj['hadeeth'] as String?) ?? '');
        final hints = ((obj['hints'] as List<dynamic>?) ?? [])
            .map((e) => _stripHtml(e.toString()))
            .where((s) => s.isNotEmpty)
            .toList();
        final words = ((obj['word_meanings'] as List<dynamic>?) ?? [])
            .whereType<Map<String, dynamic>>()
            .map((m) => (
                  _stripHtml((m['word'] as String?) ?? ''),
                  _stripHtml((m['meaning'] as String?) ?? '')
                ))
            .where((p) => p.$1.isNotEmpty && p.$2.isNotEmpty)
            .toList();

        final updatedNarrations = cluster.narrations.isEmpty
            ? [
                HadithNarration(
                  id: 'enc_$extId',
                  collectionId: HadithCollection.hadeethenc.id,
                  bookNameAr:
                      attribution.isNotEmpty ? attribution : 'موسوعة الأحاديث النبوية',
                  compilerAr: 'موسوعة الأحاديث النبوية',
                  matnAr: matn.isNotEmpty ? matn : cluster.coreMatnAr,
                  rulingAr: grade.isNotEmpty ? grade : 'مخرّج في الموسوعة',
                  rulingScholarAr: attribution,
                  authenticity: classifyHadithAuthenticity(grade),
                  explanationAr: explanation,
                  benefitsAr: hints,
                  wordMeaningsAr: words,
                  externalDetailId: extId,
                ),
              ]
            : cluster.narrations
                .asMap()
                .entries
                .map((e) => e.key == 0
                    ? e.value.copyWith(
                        bookNameAr: attribution.isNotEmpty
                            ? attribution
                            : e.value.bookNameAr,
                        rulingAr: grade.isNotEmpty ? grade : e.value.rulingAr,
                        authenticity: classifyHadithAuthenticity(
                            grade.isNotEmpty ? grade : e.value.rulingAr),
                        explanationAr: explanation,
                        benefitsAr: hints,
                        wordMeaningsAr: words,
                      )
                    : e.value)
                .toList();

        final enriched = cluster.copyWith(
          coreMatnAr: matn.isNotEmpty ? matn : cluster.coreMatnAr,
          explanationAr:
              explanation.isNotEmpty ? explanation : cluster.explanationAr,
          benefitsAr: hints.isNotEmpty ? hints : cluster.benefitsAr,
          wordMeaningsAr: words.isNotEmpty ? words : cluster.wordMeaningsAr,
          narrations: updatedNarrations,
        );
        _detailMem[extId] = enriched;
        return enriched;
      }
    } catch (_) {}
    return cluster;
  }

  Future<List<HadithCluster>> _fetchHadeethEncList({int perPage = 24}) async {
    if (perPage <= 24 && _hadeethEncTop != null) return _hadeethEncTop!;
    try {
      final resp = await http
          .get(Uri.parse(
              'https://hadeethenc.com/api/v1/hadeeths/list/?language=ar&category_id=1&page=1&per_page=$perPage'))
          .timeout(const Duration(seconds: 7));
      if (resp.statusCode != 200) return [];
      final root = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = (root['data'] as List<dynamic>?) ?? [];
      final out = <HadithCluster>[];
      for (final raw in data) {
        if (raw is! Map<String, dynamic>) continue;
        final id = (raw['id'] ?? '').toString();
        final title = _stripHtml((raw['title'] ?? '').toString());
        if (id.isEmpty || title.isEmpty) continue;
        out.add(HadithCluster(
          id: 'enc_$id',
          titleAr: title,
          coreMatnAr: title,
          topicAr: 'موسوعة الأحاديث النبوية',
          explanationAr: 'اضغط لعرض متن الحديث الكامل وتخريجه وشرحه وفوائده.',
          narrations: [
            HadithNarration(
              id: 'enc_item_$id',
              collectionId: HadithCollection.hadeethenc.id,
              bookNameAr: 'موسوعة الأحاديث النبوية',
              compilerAr: 'موسوعة الأحاديث النبوية',
              matnAr: title,
              rulingAr: 'مخرّج ومشروح',
              rulingScholarAr: 'فريق موسوعة الأحاديث',
              authenticity: HadithAuthenticity.sahih,
              externalDetailId: id,
            ),
          ],
          externalHadeethEncId: id,
        ));
      }
      if (out.isNotEmpty && _hadeethEncTop == null) {
        _hadeethEncTop = out;
      }
      return out;
    } catch (_) {
      return [];
    }
  }

  Future<List<HadithNarration>> _getOrDownloadEdition(
      HadithCollection col) async {
    final slug = col.cdnEditionSlug;
    if (slug == null) return [];
    final mem = _editionMem[slug];
    if (mem != null && mem.isNotEmpty) return mem;

    final dir = await _ensureDir();
    final file = File('${dir.path}/$slug.min.json');
    if (!await file.exists() || (await file.length()) < 200) {
      try {
        final resp = await http
            .get(Uri.parse(
                'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/$slug.min.json'))
            .timeout(const Duration(seconds: 25));
        if (resp.statusCode == 200 && resp.bodyBytes.length > 200) {
          await file.writeAsBytes(resp.bodyBytes, flush: true);
        } else {
          return [];
        }
      } catch (_) {
        return [];
      }
    }

    try {
      final raw = await file.readAsString();
      final root = jsonDecode(raw) as Map<String, dynamic>;
      final sectionsRaw =
          ((root['metadata'] as Map<String, dynamic>?)?['sections']
                  as Map<String, dynamic>?) ??
              {};
      final hadithsArr = (root['hadiths'] as List<dynamic>?) ?? [];
      final out = <HadithNarration>[];
      for (var i = 0; i < hadithsArr.length; i++) {
        final h = hadithsArr[i];
        if (h is! Map<String, dynamic>) continue;
        final rawText = (h['text'] ?? '').toString().replaceAll('\u200F', '').trim();
        if (rawText.length < 8) continue;
        final (sanad, matn) = splitSanadAndMatn(rawText);
        final numStr = (h['arabicnumber'] ?? h['hadithnumber'] ?? '').toString();
        final refBook =
            ((h['reference'] as Map<String, dynamic>?)?['book'] ?? '').toString();
        final chapter = (sectionsRaw[refBook] ?? '').toString();
        String ruling = '';
        String scholar = '';
        final grades = h['grades'];
        if (grades is List && grades.isNotEmpty && grades.first is Map) {
          final g = grades.first as Map;
          ruling = (g['grade'] ?? '').toString();
          scholar = (g['name'] ?? '').toString();
        }
        if (ruling.isEmpty) {
          ruling = (col == HadithCollection.bukhari || col == HadithCollection.muslim)
              ? 'صحيح'
              : 'مخرّج في ${col.titleAr}';
        }
        out.add(HadithNarration(
          id: '${col.id}_${numStr}_$i',
          collectionId: col.id,
          bookNameAr: col.titleAr,
          compilerAr: col.compilerAr,
          chapterTitleAr: chapter,
          hadithNumber: numStr,
          isnadChainAr: sanad,
          matnAr: matn,
          rulingAr: ruling,
          rulingScholarAr: scholar.isNotEmpty ? scholar : col.compilerAr,
          authenticity: classifyHadithAuthenticity(ruling),
        ));
      }
      _editionMem[slug] = out;
      return out;
    } catch (_) {
      return [];
    }
  }

  Future<List<HadithNarration>> _searchDorarApi(String query) async {
    final key = normalizeArabicForSearch(query);
    if (_dorarCache.containsKey(key)) return _dorarCache[key]!;
    try {
      final uri = Uri.parse(
          'https://dorar.net/dorar_api.json?skey=${Uri.encodeQueryComponent(query)}');
      final resp = await http.get(uri).timeout(const Duration(seconds: 7));
      if (resp.statusCode != 200) return [];
      var body = resp.body.trim();
      if (!body.startsWith('{') && body.contains('(') && body.endsWith(')')) {
        body = body.substring(body.indexOf('(') + 1, body.lastIndexOf(')'));
      }
      final root = jsonDecode(body) as Map<String, dynamic>;
      final ahadith = root['ahadith'];
      final out = <HadithNarration>[];
      if (ahadith is Map<String, dynamic>) {
        final html = (ahadith['result'] ?? '').toString();
        final blocks = html
            .split(RegExp(r"""<div[^>]*class=["']hadith["'][^>]*>""",
                caseSensitive: false))
            .skip(1);
        var idx = 0;
        for (final blk in blocks.take(20)) {
          final parts = blk.split(RegExp(
              r"""<div[^>]*class=["']hadith-info["'][^>]*>""",
              caseSensitive: false));
          final text = _stripHtml(parts.first)
              .replaceAll(RegExp(r'^\d+\s*-\s*'), '')
              .trim();
          if (text.length < 10) continue;
          final info = parts.length > 1 ? _stripHtml(parts[1]) : '';
          final rawi = _extractField(info, 'الراوي:', ['المحدث:', 'المصدر:', 'الصفحة']);
          final moh = _extractField(info, 'المحدث:', ['المصدر:', 'الصفحة', 'خلاصة']);
          final book = _extractField(info, 'المصدر:', ['الصفحة', 'خلاصة', 'التخريج']);
          final num = _extractField(info, 'الصفحة أو الرقم:', ['خلاصة', 'التخريج']);
          final ruling = _extractField(info, 'خلاصة حكم المحدث:', ['التخريج', 'شرح']);
          final (sanad, matn) = splitSanadAndMatn(text);
          out.add(HadithNarration(
            id: 'dorar_${idx++}',
            collectionId: _mapBookId(book),
            bookNameAr: book.isNotEmpty ? book : 'الموسوعة الحديثية (الدرر السنية)',
            compilerAr: moh.isNotEmpty ? moh : 'أهل الحديث',
            hadithNumber: num,
            companionNarratorAr: rawi,
            isnadChainAr: sanad,
            matnAr: matn,
            rulingAr: ruling.isNotEmpty ? ruling : 'مخرّج',
            rulingScholarAr: moh.isNotEmpty ? moh : 'الدرر السنية',
            authenticity: classifyHadithAuthenticity(ruling),
          ));
        }
      }
      if (out.isNotEmpty) _dorarCache[key] = out;
      return out;
    } catch (_) {
      return [];
    }
  }

  String _extractField(String src, String label, List<String> stops) {
    final idx = src.indexOf(label);
    if (idx < 0) return '';
    final after = src.substring(idx + label.length);
    var end = after.length;
    for (final s in stops) {
      final si = after.indexOf(s);
      if (si >= 0 && si < end) end = si;
    }
    return after.substring(0, end).trim();
  }

  String _mapBookId(String name) {
    final n = normalizeArabicForSearch(name);
    if (n.contains('البخاري')) return 'bukhari';
    if (n.contains('مسلم')) return 'muslim';
    if (n.contains('ابو داود') || n.contains('ابي داود')) return 'abudawud';
    if (n.contains('الترمذي')) return 'tirmidhi';
    if (n.contains('النسائي')) return 'nasai';
    if (n.contains('ابن ماجه')) return 'ibnmajah';
    if (n.contains('مالك') || n.contains('الموطا')) return 'malik';
    if (n.contains('احمد')) return 'ahmad';
    if (n.contains('النووي')) return 'nawawi';
    return 'hadeethenc';
  }

  List<HadithCluster> _filterSeed(HadithCollection col) {
    if (col == HadithCollection.all || col == HadithCollection.hadeethenc) {
      return hadithSeedClusters;
    }
    return hadithSeedClusters
        .where((c) => c.narrations.any((n) => n.collectionId == col.id))
        .toList();
  }

  HadithCluster _narrationToCluster(HadithNarration n) {
    final t = n.matnAr.replaceAll(RegExp(r'\s+'), ' ').trim();
    final title = t.length > 72 ? '${t.substring(0, 72)}…' : t;
    return HadithCluster(
      id: 'st_${n.id}',
      titleAr: title,
      coreMatnAr: n.matnAr,
      topicAr: n.chapterTitleAr.isNotEmpty ? n.chapterTitleAr : n.bookNameAr,
      explanationAr: n.explanationAr.isNotEmpty
          ? n.explanationAr
          : 'مخرّج في ${n.bookNameAr}${n.hadithNumber.isNotEmpty ? ' برقم ${n.hadithNumber}' : ''} — الحكم: ${n.rulingAr}.',
      narrations: [n],
    );
  }

  List<HadithCluster> _merge(List<HadithCluster> a, List<HadithCluster> b) {
    final out = <HadithCluster>[...a];
    final seen = a.map((e) => e.id).toSet();
    for (final c in b) {
      if (seen.add(c.id)) out.add(c);
    }
    return out;
  }

  List<String> _tokenize(String q) => normalizeArabicForSearch(q)
      .split(RegExp(r'\s+'))
      .where((t) => t.length >= 2)
      .toList();

  String _stripHtml(String input) => input
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&laquo;', '«')
      .replaceAll('&raquo;', '»')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .trim();
}

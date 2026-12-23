import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class QcfWord {
  const QcfWord({
    required this.surahId,
    required this.ayahNumber,
    required this.lineNumber,
    required this.codeV2,
    required this.isVerseEnd,
  });

  final int surahId;
  final int ayahNumber;
  final int lineNumber;
  final String codeV2;
  final bool isVerseEnd;
}

class QcfSurahHeader {
  const QcfSurahHeader({
    required this.surahId,
    required this.headerLine,
    required this.basmalahLine,
  });

  final int surahId;
  final int headerLine;
  final int? basmalahLine;
}

class QcfPageData {
  const QcfPageData({
    required this.pageNumber,
    required this.lines,
    required this.surahHeaders,
    required this.fontFamily,
    required this.fontLoaded,
  });

  final int pageNumber;
  final Map<int, List<QcfWord>> lines;
  final List<QcfSurahHeader> surahHeaders;
  final String fontFamily;
  final bool fontLoaded;
}

class MushafFontDownloadState {
  const MushafFontDownloadState({
    this.downloadedCount = 0,
    this.totalCount = MushafPageCacheService.totalRemotePages,
    this.isDownloading = false,
    this.isPaused = false,
    this.isComplete = false,
    this.failedPagesCount = 0,
    this.errorMessageAr,
  });

  final int downloadedCount;
  final int totalCount;
  final bool isDownloading;
  final bool isPaused;
  final bool isComplete;
  final int failedPagesCount;
  final String? errorMessageAr;

  double get progress =>
      totalCount <= 0 ? 0.0 : (downloadedCount / totalCount).clamp(0.0, 1.0);
  int get percent => (progress * 100).round().clamp(0, 100);
}

class MushafPageCacheService extends ChangeNotifier {
  static const int totalRemotePages = 603;
  static const String primaryCdn =
      'https://verses.quran.foundation/fonts/quran/hafs/v2/ttf';
  static const String backupCdn =
      'https://quran.com/fonts/quran/hafs/v2/ttf';

  Directory? _cacheDir;
  Map<String, dynamic>? _pagesJson;
  final Set<int> _loadedFontPages = {1}; // QCF_P1 is bundled in pubspec.yaml
  final Map<int, QcfPageData> _pageCache = {};
  final Set<int> _downloadingPages = {};
  bool _pauseRequested = false;

  MushafFontDownloadState state = const MushafFontDownloadState();

  Future<Directory> _ensureCacheDir() async {
    if (_cacheDir != null) return _cacheDir!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/mushaf_qcf_fonts');
    if (!await dir.exists()) await dir.create(recursive: true);
    _cacheDir = dir;
    return dir;
  }

  Future<void> init() async {
    await _ensureIndexLoaded();
    await refreshDownloadedCount();
  }

  Future<Map<String, dynamic>?> _ensureIndexLoaded() async {
    if (_pagesJson != null) return _pagesJson;
    try {
      final raw = await rootBundle.loadString('assets/data/qcf_pages.json');
      _pagesJson = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
    return _pagesJson;
  }

  bool isValidTtfBytes(Uint8List bytes) {
    if (bytes.length < 20000) return false;
    final isTrueType =
        bytes[0] == 0x00 && bytes[1] == 0x01 && bytes[2] == 0x00 && bytes[3] == 0x00;
    final isOpenType =
        bytes[0] == 0x4F && bytes[1] == 0x54 && bytes[2] == 0x54 && bytes[3] == 0x4F;
    final isTrueTag =
        bytes[0] == 0x74 && bytes[1] == 0x72 && bytes[2] == 0x75 && bytes[3] == 0x65;
    if (!isTrueType && !isOpenType && !isTrueTag) return false;
    final numTables = ((bytes[4] & 0xFF) << 8) | (bytes[5] & 0xFF);
    if (numTables < 1 || numTables > 64) return false;
    if (12 + numTables * 16 > bytes.length) return false;
    return true;
  }

  Future<void> refreshDownloadedCount() async {
    final dir = await _ensureCacheDir();
    var count = 0;
    for (var p = 2; p <= 604; p++) {
      final f = File('${dir.path}/p$p.ttf');
      if (await f.exists() && (await f.length()) >= 20000) {
        count++;
      }
    }
    state = MushafFontDownloadState(
      downloadedCount: count,
      totalCount: totalRemotePages,
      isComplete: count >= totalRemotePages,
    );
    notifyListeners();
  }

  Future<bool> _loadFontIntoEngine(int page, Uint8List bytes) async {
    if (_loadedFontPages.contains(page)) return true;
    try {
      final loader = FontLoader('QCF_P$page')
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
      _loadedFontPages.add(page);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Uint8List?> _downloadFontBytes(int page) async {
    for (final base in [primaryCdn, backupCdn]) {
      try {
        final resp = await http
            .get(Uri.parse('$base/p$page.ttf'))
            .timeout(const Duration(seconds: 25));
        if (resp.statusCode == 200 && isValidTtfBytes(resp.bodyBytes)) {
          return resp.bodyBytes;
        }
      } catch (_) {}
    }
    return null;
  }

  Future<bool> _ensurePageFontReady(int page, {bool allowNetwork = true}) async {
    if (page == 1) return true;
    if (_loadedFontPages.contains(page)) return true;
    final dir = await _ensureCacheDir();
    final f = File('${dir.path}/p$page.ttf');
    if (await f.exists()) {
      final bytes = await f.readAsBytes();
      if (isValidTtfBytes(bytes)) {
        return _loadFontIntoEngine(page, bytes);
      }
      await f.delete().catchError((_) => f);
    }
    if (!allowNetwork || _downloadingPages.contains(page)) return false;
    _downloadingPages.add(page);
    try {
      final bytes = await _downloadFontBytes(page);
      if (bytes != null) {
        await f.writeAsBytes(bytes, flush: true);
        return await _loadFontIntoEngine(page, bytes);
      }
      return false;
    } finally {
      _downloadingPages.remove(page);
    }
  }

  QcfPageData? getCachedPage(int page) => _pageCache[page];

  Future<QcfPageData?> getOrLoadPage(int page, {bool allowNetwork = true}) async {
    final safePage = page.clamp(1, 604);
    final cached = _pageCache[safePage];
    if (cached != null && cached.fontLoaded) return cached;

    final idx = await _ensureIndexLoaded();
    if (idx == null) return null;
    final versesArr = idx[safePage.toString()] as List<dynamic>?;
    if (versesArr == null) return null;

    final fontLoaded =
        await _ensurePageFontReady(safePage, allowNetwork: allowNetwork);

    final lines = <int, List<QcfWord>>{};
    final headers = <QcfSurahHeader>[];

    for (final vRaw in versesArr) {
      final vArr = vRaw as List<dynamic>;
      final surahId = (vArr[0] as num).toInt();
      final ayahNum = (vArr[1] as num).toInt();
      final wordsArr = vArr[2] as List<dynamic>;

      var firstWordLine = 1;
      for (var j = 0; j < wordsArr.length; j++) {
        final wArr = wordsArr[j] as List<dynamic>;
        final lineNum = ((wArr[0] as num).toInt()).clamp(1, 15);
        if (j == 0) firstWordLine = lineNum;
        final isEnd = ((wArr[1] as num).toInt()) == 1;
        final codeV2 = (wArr[2] as String?) ?? '';
        if (codeV2.isNotEmpty) {
          lines.putIfAbsent(lineNum, () => []).add(
                QcfWord(
                  surahId: surahId,
                  ayahNumber: ayahNum,
                  lineNumber: lineNum,
                  codeV2: codeV2,
                  isVerseEnd: isEnd,
                ),
              );
        }
      }

      if (ayahNum == 1) {
        final hasBasmalah = surahId != 1 && surahId != 9;
        int headerLine;
        int? basmalahLine;
        if (hasBasmalah) {
          if (firstWordLine >= 3) {
            headerLine = firstWordLine - 2;
            basmalahLine = firstWordLine - 1;
          } else if (firstWordLine == 2) {
            headerLine = 0;
            basmalahLine = 1;
          } else {
            headerLine = 0;
            basmalahLine = 0;
          }
        } else {
          headerLine = (firstWordLine - 1).clamp(0, 15);
          basmalahLine = null;
        }
        headers.add(
          QcfSurahHeader(
            surahId: surahId,
            headerLine: headerLine,
            basmalahLine: basmalahLine,
          ),
        );
      }
    }

    final data = QcfPageData(
      pageNumber: safePage,
      lines: lines,
      surahHeaders: headers,
      fontFamily: 'QCF_P$safePage',
      fontLoaded: fontLoaded,
    );
    _pageCache[safePage] = data;
    return data;
  }

  void requestPause() {
    _pauseRequested = true;
  }

  Future<void> downloadAllFonts() async {
    if (state.isDownloading) return;
    _pauseRequested = false;
    final dir = await _ensureCacheDir();

    final missing = <int>[];
    var done = 0;
    for (var p = 2; p <= 604; p++) {
      final f = File('${dir.path}/p$p.ttf');
      if (await f.exists() && (await f.length()) >= 20000) {
        done++;
      } else {
        missing.add(p);
      }
    }

    if (missing.isEmpty) {
      state = const MushafFontDownloadState(
        downloadedCount: totalRemotePages,
        totalCount: totalRemotePages,
        isComplete: true,
      );
      notifyListeners();
      return;
    }

    var failed = 0;
    var consecutiveFail = 0;
    state = MushafFontDownloadState(
      downloadedCount: done,
      totalCount: totalRemotePages,
      isDownloading: true,
    );
    notifyListeners();

    const batchSize = 4;
    for (var i = 0; i < missing.length; i += batchSize) {
      if (_pauseRequested) {
        state = MushafFontDownloadState(
          downloadedCount: done,
          totalCount: totalRemotePages,
          isPaused: true,
          failedPagesCount: failed,
        );
        notifyListeners();
        return;
      }

      final batch = missing.skip(i).take(batchSize).toList();
      final results = await Future.wait(batch.map((p) async {
        final bytes = await _downloadFontBytes(p);
        if (bytes != null) {
          final f = File('${dir.path}/p$p.ttf');
          await f.writeAsBytes(bytes, flush: true);
          _pageCache.remove(p);
          return true;
        }
        return false;
      }));

      for (final ok in results) {
        if (ok) {
          done++;
          consecutiveFail = 0;
        } else {
          failed++;
          consecutiveFail++;
        }
      }

      state = MushafFontDownloadState(
        downloadedCount: done,
        totalCount: totalRemotePages,
        isDownloading: true,
        failedPagesCount: failed,
      );
      notifyListeners();

      if (consecutiveFail >= 12) {
        state = MushafFontDownloadState(
          downloadedCount: done,
          totalCount: totalRemotePages,
          isPaused: true,
          failedPagesCount: failed,
          errorMessageAr:
              'تعذر الاتصال بخادم الخطوط. تأكد من الإنترنت وحاول الاستكمال.',
        );
        notifyListeners();
        return;
      }
    }

    state = MushafFontDownloadState(
      downloadedCount: done,
      totalCount: totalRemotePages,
      isComplete: done >= totalRemotePages,
      failedPagesCount: failed,
      errorMessageAr: failed > 0
          ? 'تعذر تحميل بعض الصفحات ($failed). اضغط لإعادة المحاولة.'
          : null,
    );
    notifyListeners();
  }
}

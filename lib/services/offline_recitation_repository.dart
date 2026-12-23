import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/quran_models.dart';

class SurahDownloadState {
  const SurahDownloadState({
    this.isDownloaded = false,
    this.isDownloading = false,
    this.progress = 0.0,
    this.fileSizeBytes = 0,
    this.filePath,
    this.errorAr,
  });

  final bool isDownloaded;
  final bool isDownloading;
  final double progress;
  final int fileSizeBytes;
  final String? filePath;
  final String? errorAr;
}

class OfflineRecitationRepository extends ChangeNotifier {
  static const int _minValidMp3Bytes = 10000;
  Directory? _rootDir;
  final Map<String, SurahDownloadState> _states = {};
  final Set<String> _cancelFlags = {};
  bool isBatchRunning = false;
  String? batchReciterId;
  int batchDone = 0;

  Future<Directory> _ensureRoot() async {
    if (_rootDir != null) return _rootDir!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/offline_recitations');
    if (!await dir.exists()) await dir.create(recursive: true);
    _rootDir = dir;
    return dir;
  }

  String keyFor(String reciterId, int surahId) => '${reciterId}_$surahId';

  SurahDownloadState statusFor(String reciterId, int surahId) =>
      _states[keyFor(reciterId, surahId)] ?? const SurahDownloadState();

  Future<File?> getDownloadedFile(String reciterId, int surahId) async {
    final root = await _ensureRoot();
    final f = File('${root.path}/$reciterId/s$surahId.mp3');
    if (await f.exists() && (await f.length()) > _minValidMp3Bytes) return f;
    return null;
  }

  Future<void> refreshAllStatuses() async {
    final root = await _ensureRoot();
    for (final rec in offlineReciters) {
      final rDir = Directory('${root.path}/${rec.id}');
      if (!await rDir.exists()) continue;
      await for (final entity in rDir.list()) {
        if (entity is File && entity.path.endsWith('.mp3')) {
          final name = entity.uri.pathSegments.last;
          if (name.startsWith('s')) {
            final sId = int.tryParse(name.substring(1, name.length - 4));
            final len = await entity.length();
            if (sId != null && len > _minValidMp3Bytes) {
              _states[keyFor(rec.id, sId)] = SurahDownloadState(
                isDownloaded: true,
                fileSizeBytes: len,
                filePath: entity.path,
              );
            }
          }
        }
      }
    }
    notifyListeners();
  }

  int countDownloadedFor(String reciterId) {
    var count = 0;
    for (var s = 1; s <= 114; s++) {
      if (_states[keyFor(reciterId, s)]?.isDownloaded == true) count++;
    }
    return count;
  }

  double get totalDownloadedMb {
    var bytes = 0;
    for (final st in _states.values) {
      if (st.isDownloaded) bytes += st.fileSizeBytes;
    }
    return bytes / (1024 * 1024);
  }

  Future<bool> downloadSurah(OfflineReciter reciter, int surahId) async {
    final key = keyFor(reciter.id, surahId);
    if (_states[key]?.isDownloading == true) return false;
    final existing = await getDownloadedFile(reciter.id, surahId);
    if (existing != null) {
      _states[key] = SurahDownloadState(
        isDownloaded: true,
        fileSizeBytes: await existing.length(),
        filePath: existing.path,
      );
      notifyListeners();
      return true;
    }

    _cancelFlags.remove(key);
    _states[key] = const SurahDownloadState(isDownloading: true, progress: 0.05);
    notifyListeners();

    final root = await _ensureRoot();
    final rDir = Directory('${root.path}/${reciter.id}');
    if (!await rDir.exists()) await rDir.create(recursive: true);
    final target = File('${rDir.path}/s$surahId.mp3');

    for (final url in reciter.buildSurahDownloadUrls(surahId)) {
      if (_cancelFlags.contains(key)) {
        _states[key] = const SurahDownloadState();
        notifyListeners();
        return false;
      }
      try {
        final client = http.Client();
        try {
          final req = http.Request('GET', Uri.parse(url));
          final resp = await client.send(req).timeout(const Duration(seconds: 30));
          if (resp.statusCode != 200) continue;
          final total = resp.contentLength ?? 0;
          var received = 0;
          final tmp = File('${target.path}.tmp');
          final sink = tmp.openWrite();
          await for (final chunk in resp.stream) {
            if (_cancelFlags.contains(key)) {
              await sink.close();
              if (await tmp.exists()) await tmp.delete();
              _states[key] = const SurahDownloadState();
              notifyListeners();
              return false;
            }
            sink.add(chunk);
            received += chunk.length;
            if (total > 0) {
              _states[key] = SurahDownloadState(
                isDownloading: true,
                progress: (received / total).clamp(0.0, 0.99),
              );
              notifyListeners();
            }
          }
          await sink.flush();
          await sink.close();
          if (received > _minValidMp3Bytes) {
            if (await target.exists()) await target.delete();
            await tmp.rename(target.path);
            _states[key] = SurahDownloadState(
              isDownloaded: true,
              progress: 1.0,
              fileSizeBytes: received,
              filePath: target.path,
            );
            notifyListeners();
            return true;
          }
          if (await tmp.exists()) await tmp.delete();
        } finally {
          client.close();
        }
      } catch (_) {}
    }

    _states[key] = const SurahDownloadState(errorAr: 'فشل التحميل');
    notifyListeners();
    return false;
  }

  Future<void> downloadFullMushaf(OfflineReciter reciter) async {
    if (isBatchRunning) return;
    isBatchRunning = true;
    batchReciterId = reciter.id;
    batchDone = countDownloadedFor(reciter.id);
    notifyListeners();

    for (var s = 1; s <= 114; s++) {
      if (!isBatchRunning) break;
      final ok = await downloadSurah(reciter, s);
      if (ok) batchDone = countDownloadedFor(reciter.id);
      notifyListeners();
    }
    isBatchRunning = false;
    notifyListeners();
  }

  void cancelBatch() {
    isBatchRunning = false;
    for (var s = 1; s <= 114; s++) {
      if (batchReciterId != null) _cancelFlags.add(keyFor(batchReciterId!, s));
    }
    notifyListeners();
  }

  Future<void> deleteSurah(String reciterId, int surahId) async {
    final f = await getDownloadedFile(reciterId, surahId);
    if (f != null && await f.exists()) await f.delete();
    _states.remove(keyFor(reciterId, surahId));
    notifyListeners();
  }

  Future<void> deleteAllForReciter(String reciterId) async {
    final root = await _ensureRoot();
    final dir = Directory('${root.path}/$reciterId');
    if (await dir.exists()) await dir.delete(recursive: true);
    _states.removeWhere((k, _) => k.startsWith('${reciterId}_'));
    notifyListeners();
  }
}

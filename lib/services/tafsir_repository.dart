import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/quran_models.dart';

class TafsirRepository {
  final Map<String, Map<int, String>> _memCache = {};
  Directory? _cacheDir;

  Future<Directory> _ensureDir() async {
    if (_cacheDir != null) return _cacheDir!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/tafsir_cache');
    if (!await dir.exists()) await dir.create(recursive: true);
    _cacheDir = dir;
    return dir;
  }

  Future<String?> getAyahTafsir({
    required TafsirBook book,
    required int surahId,
    required int ayahNumber,
  }) async {
    final key = '${book.slug}:$surahId';
    final mem = _memCache[key]?[ayahNumber];
    if (mem != null && mem.isNotEmpty) return mem;

    final dir = await _ensureDir();
    final file = File('${dir.path}/${book.slug}_$surahId.json');
    if (await file.exists()) {
      try {
        final obj = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        final map = obj.map((k, v) => MapEntry(int.parse(k), v.toString()));
        _memCache[key] = map;
        final hit = map[ayahNumber];
        if (hit != null && hit.isNotEmpty) return hit;
      } catch (_) {}
    }

    // Primary: full Surah JSON from spa5k/tafsir_api
    try {
      final resp = await http
          .get(Uri.parse(
              'https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@main/tafsir/${book.slug}/$surahId.json'))
          .timeout(const Duration(seconds: 18));
      if (resp.statusCode == 200) {
        final map = _parseSurahTafsir(resp.body);
        if (map.isNotEmpty) {
          _memCache[key] = map;
          await file.writeAsString(
            jsonEncode(map.map((k, v) => MapEntry(k.toString(), v))),
          );
          final found = map[ayahNumber];
          if (found != null && found.isNotEmpty) return found;
        }
      }
    } catch (_) {}

    // Fallback 1: single ayah endpoint
    try {
      final resp = await http
          .get(Uri.parse(
              'https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@main/tafsir/${book.slug}/$surahId/$ayahNumber.json'))
          .timeout(const Duration(seconds: 12));
      if (resp.statusCode == 200) {
        final obj = jsonDecode(resp.body) as Map<String, dynamic>;
        final text = _stripHtml((obj['text'] as String?) ?? '');
        if (text.isNotEmpty) return text;
      }
    } catch (_) {}

    // Fallback 2: AlQuran Cloud for Al-Muyassar
    if (book == TafsirBook.muyassar) {
      try {
        final resp = await http
            .get(Uri.parse(
                'https://api.alquran.cloud/v1/ayah/$surahId:$ayahNumber/ar.muyassar'))
            .timeout(const Duration(seconds: 12));
        if (resp.statusCode == 200) {
          final root = jsonDecode(resp.body) as Map<String, dynamic>;
          final text = _stripHtml(
              ((root['data'] as Map<String, dynamic>?)?['text'] as String?) ?? '');
          if (text.isNotEmpty) return text;
        }
      } catch (_) {}
    }

    return null;
  }

  Map<int, String> _parseSurahTafsir(String raw) {
    final result = <int, String>{};
    try {
      final decoded = jsonDecode(raw.trim());
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            final num = (item['ayah'] ?? item['numberInSurah']) as int?;
            final text = _stripHtml((item['text'] as String?) ?? '');
            if (num != null && text.isNotEmpty) result[num] = text;
          }
        }
      } else if (decoded is Map<String, dynamic>) {
        final ayahs = decoded['ayahs'];
        if (ayahs is List) {
          for (final item in ayahs) {
            if (item is Map<String, dynamic>) {
              final num = (item['ayah'] ?? item['numberInSurah']) as int?;
              final text = _stripHtml((item['text'] as String?) ?? '');
              if (num != null && text.isNotEmpty) result[num] = text;
            }
          }
        }
      }
    } catch (_) {}
    return result;
  }

  String _stripHtml(String input) {
    if (input.isEmpty) return '';
    return input
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}

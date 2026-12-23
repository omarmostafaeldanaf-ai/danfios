import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dhikr_reminder_models.dart';
import '../models/prayer_models.dart';
import '../models/quran_models.dart';
import '../theme/app_theme.dart';

class SettingsService {
  static const _kTheme = 'theme_style';
  static const _kQuranMode = 'quran_read_mode';
  static const _kQuranFontSize = 'quran_font_size';
  static const _kQuranFontWeight = 'quran_font_weight';
  static const _kSheikhId = 'selected_sheikh_id';
  static const _kOfflineReciterId = 'selected_offline_reciter_id';
  static const _kCalcMethod = 'calc_method';
  static const _kMadhab = 'madhab';
  static const _kCityName = 'city_name';
  static const _kLat = 'latitude';
  static const _kLon = 'longitude';
  static const _kHijriOffset = 'hijri_offset';
  static const _kEnabledAdhan = 'enabled_adhan_prayers';
  static const _kFullScreenAdhan = 'full_screen_adhan_enabled';
  static const _kFavRadios = 'favorite_radio_ids';
  static const _kBookmarkReading = 'quran_bookmark';
  static const _kBookmarkWird = 'quran_bookmark_wird';
  static const _kBookmarkMemo = 'quran_bookmark_memo';
  static const _kKhatmah = 'khatmah_plan';
  static const _kTasbeehCount = 'tasbeeh_count';
  static const _kTasbeehTotal = 'tasbeeh_total_lifetime';
  static const _kTasbeehPhrase = 'tasbeeh_phrase';
  static const _kDhikrRemEnabled = 'dhikr_rem_enabled';
  static const _kDhikrRemInterval = 'dhikr_rem_interval_min';
  static const _kDhikrRemMode = 'dhikr_rem_mode';
  static const _kDhikrRemPhraseIds = 'dhikr_rem_phrase_ids';
  static const _kDhikrRemQuietEnabled = 'dhikr_rem_quiet_enabled';
  static const _kDhikrRemQuietStart = 'dhikr_rem_quiet_start';
  static const _kDhikrRemQuietEnd = 'dhikr_rem_quiet_end';
  static const _kDhikrCustomPhrases = 'dhikr_custom_phrases';
  static const _kFavoriteHadiths = 'favorite_hadith_ids';

  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  AppThemeStyle get themeStyle => AppThemeStyle.fromId(_prefs.getString(_kTheme));
  Future<void> setThemeStyle(AppThemeStyle style) =>
      _prefs.setString(_kTheme, style.id);

  QuranReadMode get quranReadMode =>
      QuranReadMode.fromId(_prefs.getString(_kQuranMode));
  Future<void> setQuranReadMode(QuranReadMode mode) =>
      _prefs.setString(_kQuranMode, mode.id);

  double get quranFontSize => _prefs.getDouble(_kQuranFontSize) ?? 22.0;
  Future<void> setQuranFontSize(double size) =>
      _prefs.setDouble(_kQuranFontSize, size);

  QuranFontWeight get quranFontWeight =>
      QuranFontWeight.fromId(_prefs.getString(_kQuranFontWeight));
  Future<void> setQuranFontWeight(QuranFontWeight w) =>
      _prefs.setString(_kQuranFontWeight, w.id);

  String get selectedSheikhId => _prefs.getString(_kSheikhId) ?? 'mulla';
  Future<void> setSelectedSheikhId(String id) =>
      _prefs.setString(_kSheikhId, id);

  String get selectedOfflineReciterId =>
      _prefs.getString(_kOfflineReciterId) ?? 'alafasy';
  Future<void> setSelectedOfflineReciterId(String id) =>
      _prefs.setString(_kOfflineReciterId, id);

  CalculationMethod get calculationMethod =>
      CalculationMethod.fromId(_prefs.getString(_kCalcMethod));
  Future<void> setCalculationMethod(CalculationMethod m) =>
      _prefs.setString(_kCalcMethod, m.id);

  Madhab get madhab => Madhab.fromId(_prefs.getString(_kMadhab));
  Future<void> setMadhab(Madhab m) => _prefs.setString(_kMadhab, m.id);

  String get cityName => _prefs.getString(_kCityName) ?? 'القاهرة، مصر';
  double get latitude => _prefs.getDouble(_kLat) ?? 30.0444;
  double get longitude => _prefs.getDouble(_kLon) ?? 31.2357;
  Future<void> setLocation(String city, double lat, double lon) async {
    await _prefs.setString(_kCityName, city);
    await _prefs.setDouble(_kLat, lat);
    await _prefs.setDouble(_kLon, lon);
  }

  int get hijriOffset => _prefs.getInt(_kHijriOffset) ?? 0;
  Future<void> setHijriOffset(int offset) =>
      _prefs.setInt(_kHijriOffset, offset.clamp(-2, 2));

  Set<String> get enabledAdhanPrayers {
    final list = _prefs.getStringList(_kEnabledAdhan);
    if (list == null) return {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'};
    return list.toSet();
  }

  Future<void> setEnabledAdhanPrayers(Set<String> ids) =>
      _prefs.setStringList(_kEnabledAdhan, ids.toList());

  bool get fullScreenAdhanEnabled => _prefs.getBool(_kFullScreenAdhan) ?? true;
  Future<void> setFullScreenAdhanEnabled(bool v) =>
      _prefs.setBool(_kFullScreenAdhan, v);

  Set<String> get favoriteRadioIds =>
      (_prefs.getStringList(_kFavRadios) ?? []).toSet();
  Future<void> setFavoriteRadioIds(Set<String> ids) =>
      _prefs.setStringList(_kFavRadios, ids.toList());

  Set<String> get favoriteHadithIds =>
      (_prefs.getStringList(_kFavoriteHadiths) ?? []).toSet();
  Future<void> setFavoriteHadithIds(Set<String> ids) =>
      _prefs.setStringList(_kFavoriteHadiths, ids.toList());

  QuranBookmark? _readBookmark(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return QuranBookmark.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  MultiBookmarksState get multiBookmarks => MultiBookmarksState(
        reading: _readBookmark(_kBookmarkReading) ?? const QuranBookmark(),
        wird: _readBookmark(_kBookmarkWird),
        memorization: _readBookmark(_kBookmarkMemo),
      );

  Future<void> setBookmarkSlot(BookmarkSlot slot, QuranBookmark b) {
    final key = switch (slot) {
      BookmarkSlot.reading => _kBookmarkReading,
      BookmarkSlot.wird => _kBookmarkWird,
      BookmarkSlot.memorization => _kBookmarkMemo,
    };
    return _prefs.setString(key, jsonEncode(b.toJson()));
  }

  KhatmahPlan get khatmahPlan {
    final raw = _prefs.getString(_kKhatmah);
    if (raw == null || raw.isEmpty) return const KhatmahPlan();
    try {
      return KhatmahPlan.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const KhatmahPlan();
    }
  }

  Future<void> setKhatmahPlan(KhatmahPlan plan) =>
      _prefs.setString(_kKhatmah, jsonEncode(plan.toJson()));

  int get tasbeehCount => _prefs.getInt(_kTasbeehCount) ?? 0;
  Future<void> setTasbeehCount(int v) => _prefs.setInt(_kTasbeehCount, v);

  int get tasbeehTotal => _prefs.getInt(_kTasbeehTotal) ?? 0;
  Future<void> setTasbeehTotal(int v) => _prefs.setInt(_kTasbeehTotal, v);

  String get tasbeehPhraseId => _prefs.getString(_kTasbeehPhrase) ?? 'subhanallah';
  Future<void> setTasbeehPhraseId(String id) =>
      _prefs.setString(_kTasbeehPhrase, id);

  bool get dhikrReminderEnabled => _prefs.getBool(_kDhikrRemEnabled) ?? false;
  Future<void> setDhikrReminderEnabled(bool v) =>
      _prefs.setBool(_kDhikrRemEnabled, v);

  int get dhikrReminderInterval => _prefs.getInt(_kDhikrRemInterval) ?? 30;
  Future<void> setDhikrReminderInterval(int m) =>
      _prefs.setInt(_kDhikrRemInterval, m);

  DhikrReminderMode get dhikrReminderMode =>
      DhikrReminderMode.fromId(_prefs.getString(_kDhikrRemMode));
  Future<void> setDhikrReminderMode(DhikrReminderMode m) =>
      _prefs.setString(_kDhikrRemMode, m.id);

  List<String> get dhikrReminderPhraseIds =>
      _prefs.getStringList(_kDhikrRemPhraseIds) ?? ['salawat_short'];
  Future<void> setDhikrReminderPhraseIds(List<String> ids) =>
      _prefs.setStringList(_kDhikrRemPhraseIds, ids);

  bool get dhikrQuietEnabled => _prefs.getBool(_kDhikrRemQuietEnabled) ?? true;
  Future<void> setDhikrQuietEnabled(bool v) =>
      _prefs.setBool(_kDhikrRemQuietEnabled, v);

  int get dhikrQuietStartHour => _prefs.getInt(_kDhikrRemQuietStart) ?? 23;
  Future<void> setDhikrQuietStartHour(int h) =>
      _prefs.setInt(_kDhikrRemQuietStart, h);

  int get dhikrQuietEndHour => _prefs.getInt(_kDhikrRemQuietEnd) ?? 6;
  Future<void> setDhikrQuietEndHour(int h) =>
      _prefs.setInt(_kDhikrRemQuietEnd, h);

  List<DhikrReminderPhrase> get customDhikrPhrases {
    final raw = _prefs.getString(_kDhikrCustomPhrases);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(DhikrReminderPhrase.fromCustomJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> setCustomDhikrPhrases(List<DhikrReminderPhrase> list) =>
      _prefs.setString(
        _kDhikrCustomPhrases,
        jsonEncode(list.map((e) => e.toJson()).toList()),
      );
}

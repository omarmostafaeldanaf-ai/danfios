import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prayer_models.dart';
import '../models/quran_models.dart';
import '../theme/app_theme.dart';

class SettingsService {
  static const _kTheme = 'theme_style';
  static const _kQuranMode = 'quran_read_mode';
  static const _kQuranFontSize = 'quran_font_size';
  static const _kSheikhId = 'selected_sheikh_id';
  static const _kCalcMethod = 'calc_method';
  static const _kMadhab = 'madhab';
  static const _kCityName = 'city_name';
  static const _kLat = 'latitude';
  static const _kLon = 'longitude';
  static const _kHijriOffset = 'hijri_offset';
  static const _kEnabledAdhan = 'enabled_adhan_prayers';
  static const _kFavRadios = 'favorite_radio_ids';
  static const _kBookmark = 'quran_bookmark';
  static const _kKhatmah = 'khatmah_plan';
  static const _kTasbeehCount = 'tasbeeh_count';
  static const _kTasbeehPhrase = 'tasbeeh_phrase';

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

  double get quranFontSize => _prefs.getDouble(_kQuranFontSize) ?? 23.0;
  Future<void> setQuranFontSize(double size) =>
      _prefs.setDouble(_kQuranFontSize, size);

  String get selectedSheikhId => _prefs.getString(_kSheikhId) ?? 'mulla';
  Future<void> setSelectedSheikhId(String id) =>
      _prefs.setString(_kSheikhId, id);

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

  Set<String> get favoriteRadioIds =>
      (_prefs.getStringList(_kFavRadios) ?? []).toSet();
  Future<void> setFavoriteRadioIds(Set<String> ids) =>
      _prefs.setStringList(_kFavRadios, ids.toList());

  QuranBookmark get bookmark {
    final raw = _prefs.getString(_kBookmark);
    if (raw == null || raw.isEmpty) return const QuranBookmark();
    try {
      return QuranBookmark.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const QuranBookmark();
    }
  }

  Future<void> setBookmark(QuranBookmark b) =>
      _prefs.setString(_kBookmark, jsonEncode(b.toJson()));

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

  String get tasbeehPhraseId => _prefs.getString(_kTasbeehPhrase) ?? 'subhanallah';
  Future<void> setTasbeehPhraseId(String id) =>
      _prefs.setString(_kTasbeehPhrase, id);
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:just_audio/just_audio.dart';
import '../models/adhkar_models.dart';
import '../models/prayer_models.dart';
import '../models/quran_models.dart';
import '../models/radio_models.dart';
import '../services/audio_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_calculator.dart';
import '../services/quran_repository.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

class AppController extends ChangeNotifier {
  AppController({
    required this.settings,
    required this.quranRepo,
    required this.audio,
    required this.notifications,
  });

  final SettingsService settings;
  final QuranRepository quranRepo;
  final AudioService audio;
  final NotificationService notifications;

  bool isReady = false;
  bool isLocating = false;
  String? audioError;
  bool isAudioPlaying = false;
  bool isAudioBuffering = false;

  late AppThemeStyle themeStyle;
  late QuranReadMode quranReadMode;
  late double quranFontSize;
  late String selectedSheikhId;
  late CalculationMethod calcMethod;
  late Madhab madhab;
  late String cityName;
  late double latitude;
  late double longitude;
  late int hijriOffset;
  late Set<String> enabledAdhanPrayers;
  late Set<String> favoriteRadioIds;
  late QuranBookmark bookmark;
  late KhatmahPlan khatmahPlan;
  late int tasbeehCount;
  late String tasbeehPhraseId;

  List<PrayerTimeEntry> todayPrayers = [];
  Timer? _clockTimer;
  StreamSubscription<PlayerState>? _audioSub;

  AlDanafPalette get palette => AlDanafPalette.of(themeStyle);

  SheikhMuezzin get selectedSheikh => famousSheikhs.firstWhere(
        (s) => s.id == selectedSheikhId,
        orElse: () => famousSheikhs.first,
      );

  TasbeehPhrase get currentTasbeehPhrase => tasbeehPhrases.firstWhere(
        (p) => p.id == tasbeehPhraseId,
        orElse: () => tasbeehPhrases.first,
      );

  RadioStation? get activeRadioStation {
    if (audio.activeKind != 'radio' || audio.activeId == null) return null;
    for (final s in builtinRadioStations) {
      if (s.id == audio.activeId) return s;
    }
    return null;
  }

  PrayerTimeEntry? get nextPrayer {
    for (final p in todayPrayers) {
      if (p.isNext) return p;
    }
    return todayPrayers.isNotEmpty ? todayPrayers.first : null;
  }

  Duration get timeUntilNextPrayer {
    final next = nextPrayer;
    if (next == null) return Duration.zero;
    final now = DateTime.now();
    var target = next.dateTime;
    if (target.isBefore(now)) {
      target = target.add(const Duration(days: 1));
    }
    return target.difference(now);
  }

  String get todayKey {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> init() async {
    await settings.init();
    themeStyle = settings.themeStyle;
    quranReadMode = settings.quranReadMode;
    quranFontSize = settings.quranFontSize;
    selectedSheikhId = settings.selectedSheikhId;
    calcMethod = settings.calculationMethod;
    madhab = settings.madhab;
    cityName = settings.cityName;
    latitude = settings.latitude;
    longitude = settings.longitude;
    hijriOffset = settings.hijriOffset;
    enabledAdhanPrayers = settings.enabledAdhanPrayers;
    favoriteRadioIds = settings.favoriteRadioIds;
    bookmark = settings.bookmark;
    khatmahPlan = settings.khatmahPlan;
    tasbeehCount = settings.tasbeehCount;
    tasbeehPhraseId = settings.tasbeehPhraseId;

    recalculatePrayers();
    await quranRepo.ensureLoaded();

    _audioSub = audio.playerStateStream.listen((state) {
      isAudioPlaying = state.playing &&
          state.processingState != ProcessingState.completed;
      isAudioBuffering = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      notifyListeners();
    });

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      if (now.second == 0) {
        recalculatePrayers();
      }
      notifyListeners();
    });

    isReady = true;
    notifyListeners();
  }

  void recalculatePrayers() {
    todayPrayers = PrayerCalculator.calculateDayPrayers(
      latitude: latitude,
      longitude: longitude,
      method: calcMethod,
      madhab: madhab,
    );
  }

  Future<void> setTheme(AppThemeStyle style) async {
    themeStyle = style;
    await settings.setThemeStyle(style);
    notifyListeners();
  }

  Future<void> setQuranReadMode(QuranReadMode mode) async {
    quranReadMode = mode;
    await settings.setQuranReadMode(mode);
    notifyListeners();
  }

  Future<void> setQuranFontSize(double size) async {
    quranFontSize = size.clamp(16.0, 36.0);
    await settings.setQuranFontSize(quranFontSize);
    notifyListeners();
  }

  Future<void> saveBookmark(Ayah ayah) async {
    bookmark = QuranBookmark(
      surahId: ayah.surahId,
      surahName: ayah.surahName,
      ayahNumberInSurah: ayah.numberInSurah,
      page: ayah.page,
      juz: ayah.juz,
      hizbQuarter: ayah.hizbQuarter,
      snippet: ayah.text.length > 70
          ? '${ayah.text.substring(0, 70)}…'
          : ayah.text,
    );
    await settings.setBookmark(bookmark);
    notifyListeners();
  }

  Future<void> setCity(CityPreset city) async {
    cityName = city.nameAr;
    latitude = city.latitude;
    longitude = city.longitude;
    await settings.setLocation(cityName, latitude, longitude);
    recalculatePrayers();
    await _rescheduleNotifications();
    notifyListeners();
  }

  Future<String?> updateLocationFromGps() async {
    isLocating = true;
    notifyListeners();
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return 'يرجى تفعيل خدمة الموقع (GPS) على الجهاز.';
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return 'لم يتم منح صلاحية الوصول للموقع.';
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.medium),
      );
      latitude = pos.latitude;
      longitude = pos.longitude;
      cityName = 'موقعي الحالي (GPS)';
      await settings.setLocation(cityName, latitude, longitude);
      recalculatePrayers();
      await _rescheduleNotifications();
      return null;
    } catch (e) {
      return 'تعذر تحديد الموقع: $e';
    } finally {
      isLocating = false;
      notifyListeners();
    }
  }

  Future<void> setCalculationMethod(CalculationMethod m) async {
    calcMethod = m;
    await settings.setCalculationMethod(m);
    recalculatePrayers();
    await _rescheduleNotifications();
    notifyListeners();
  }

  Future<void> setMadhab(Madhab m) async {
    madhab = m;
    await settings.setMadhab(m);
    recalculatePrayers();
    await _rescheduleNotifications();
    notifyListeners();
  }

  Future<void> setSelectedSheikh(String id) async {
    selectedSheikhId = id;
    await settings.setSelectedSheikhId(id);
    notifyListeners();
  }

  Future<void> setHijriOffset(int offset) async {
    hijriOffset = offset.clamp(-2, 2);
    await settings.setHijriOffset(hijriOffset);
    notifyListeners();
  }

  Future<void> toggleAdhanPrayer(String prayerId) async {
    final next = Set<String>.from(enabledAdhanPrayers);
    if (next.contains(prayerId)) {
      next.remove(prayerId);
    } else {
      next.add(prayerId);
    }
    enabledAdhanPrayers = next;
    await settings.setEnabledAdhanPrayers(next);
    await _rescheduleNotifications();
    notifyListeners();
  }

  Future<void> _rescheduleNotifications() async {
    try {
      await notifications.schedulePrayerNotifications(
        prayers: todayPrayers,
        enabledPrayerIds: enabledAdhanPrayers,
      );
    } catch (_) {}
  }

  Future<void> toggleFavoriteRadio(String id) async {
    final next = Set<String>.from(favoriteRadioIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    favoriteRadioIds = next;
    await settings.setFavoriteRadioIds(next);
    notifyListeners();
  }

  Future<void> playRadio(RadioStation station) async {
    audioError = null;
    notifyListeners();
    try {
      await audio.playRadio(station);
    } catch (_) {
      audioError = 'تعذر الاتصال ببث الإذاعة حالياً. تأكد من الإنترنت.';
      notifyListeners();
    }
  }

  Future<void> previewAdhan(SheikhMuezzin sheikh) async {
    audioError = null;
    try {
      await audio.playAsset('adhan', sheikh.id, sheikh.assetPath);
    } catch (_) {
      audioError = 'تعذر تشغيل ملف الأذان.';
      notifyListeners();
    }
  }

  Future<void> playDhikrSample(DhikrAudioSample sample) async {
    audioError = null;
    try {
      await audio.playAsset('dhikr', sample.id, sample.assetPath);
    } catch (_) {
      audioError = 'تعذر تشغيل المقطع الصوتي.';
      notifyListeners();
    }
  }

  Future<void> stopAudio() async {
    await audio.stop();
    notifyListeners();
  }

  Future<void> startKhatmah(int targetDays) async {
    khatmahPlan = KhatmahPlan(
      isActive: true,
      targetDays: targetDays,
      currentPage: 1,
      completedDaysCount: 0,
      lastCompletedDayKey: '',
      isCompleted: false,
    );
    await settings.setKhatmahPlan(khatmahPlan);
    notifyListeners();
  }

  Future<void> completeTodayWird() async {
    final nextPage = khatmahPlan.todayToPage + 1;
    final done = nextPage > KhatmahPlan.totalPages;
    khatmahPlan = khatmahPlan.copyWith(
      currentPage: done ? KhatmahPlan.totalPages : nextPage,
      completedDaysCount: khatmahPlan.completedDaysCount + 1,
      lastCompletedDayKey: todayKey,
      isCompleted: done,
    );
    await settings.setKhatmahPlan(khatmahPlan);
    notifyListeners();
  }

  Future<void> resetKhatmah() async {
    khatmahPlan = const KhatmahPlan();
    await settings.setKhatmahPlan(khatmahPlan);
    notifyListeners();
  }

  Future<void> incrementTasbeeh() async {
    tasbeehCount += 1;
    await settings.setTasbeehCount(tasbeehCount);
    notifyListeners();
  }

  Future<void> resetTasbeeh() async {
    tasbeehCount = 0;
    await settings.setTasbeehCount(0);
    notifyListeners();
  }

  Future<void> selectTasbeehPhrase(String id) async {
    tasbeehPhraseId = id;
    tasbeehCount = 0;
    await settings.setTasbeehPhraseId(id);
    await settings.setTasbeehCount(0);
    notifyListeners();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _audioSub?.cancel();
    audio.dispose();
    super.dispose();
  }
}

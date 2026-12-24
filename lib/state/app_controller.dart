import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:just_audio/just_audio.dart';
import '../models/adhkar_models.dart';
import '../models/dhikr_reminder_models.dart';
import '../models/prayer_models.dart';
import '../models/quran_models.dart';
import '../models/radio_models.dart';
import '../services/audio_service.dart';
import '../services/hadith_repository.dart';
import '../services/mushaf_page_cache_service.dart';
import '../services/notification_service.dart';
import '../services/offline_recitation_repository.dart';
import '../services/prayer_calculator.dart';
import '../services/quran_repository.dart';
import '../services/settings_service.dart';
import '../services/tafsir_repository.dart';
import '../theme/app_theme.dart';

class AppController extends ChangeNotifier {
  AppController({
    required this.settings,
    required this.quranRepo,
    required this.mushafCache,
    required this.tafsirRepo,
    required this.hadithRepo,
    required this.offlineRepo,
    required this.audio,
    required this.notifications,
  });

  final SettingsService settings;
  final QuranRepository quranRepo;
  final MushafPageCacheService mushafCache;
  final TafsirRepository tafsirRepo;
  final HadithRepository hadithRepo;
  final OfflineRecitationRepository offlineRepo;
  final AudioService audio;
  final NotificationService notifications;

  bool isReady = false;
  bool isLocating = false;
  String? audioError;
  bool isAudioPlaying = false;
  bool isAudioBuffering = false;
  Duration audioPosition = Duration.zero;
  Duration audioDuration = Duration.zero;

  late AppThemeStyle themeStyle;
  late QuranReadMode quranReadMode;
  late double quranFontSize;
  late QuranFontWeight quranFontWeight;
  late String selectedSheikhId;
  late String selectedOfflineReciterId;
  late CalculationMethod calcMethod;
  late Madhab madhab;
  late String cityName;
  late double latitude;
  late double longitude;
  late int hijriOffset;
  late Set<String> enabledAdhanPrayers;
  late bool fullScreenAdhanEnabled;
  late Set<String> favoriteRadioIds;
  late Set<String> favoriteHadithIds;
  late MultiBookmarksState multiBookmarks;
  late KhatmahPlan khatmahPlan;
  late int tasbeehCount;
  late int tasbeehTotal;
  late String tasbeehPhraseId;

  late bool dhikrReminderEnabled;
  late int dhikrReminderInterval;
  late DhikrReminderMode dhikrReminderMode;
  late List<String> dhikrReminderPhraseIds;
  late bool dhikrQuietEnabled;
  late int dhikrQuietStartHour;
  late int dhikrQuietEndHour;
  late List<DhikrReminderPhrase> customDhikrPhrases;

  List<PrayerTimeEntry> todayPrayers = [];
  Timer? _clockTimer;
  List<Ayah> _ayahQueue = [];
  int _ayahQueueIndex = -1;
  bool _isAdvancingAyah = false;

  StreamSubscription<PlayerState>? _audioSub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;

  AlDanafPalette get palette => AlDanafPalette.of(themeStyle);
  QuranBookmark get bookmark => multiBookmarks.reading;

  SheikhMuezzin get selectedSheikh => famousSheikhs.firstWhere(
        (s) => s.id == selectedSheikhId,
        orElse: () => famousSheikhs.first,
      );

  OfflineReciter get selectedOfflineReciter => offlineReciters.firstWhere(
        (r) => r.id == selectedOfflineReciterId,
        orElse: () => offlineReciters.first,
      );

  TasbeehPhrase get currentTasbeehPhrase => tasbeehPhrases.firstWhere(
        (p) => p.id == tasbeehPhraseId,
        orElse: () => tasbeehPhrases.first,
      );

  List<DhikrReminderPhrase> get allDhikrReminderPhrases => [
        ...builtinDhikrReminderPhrases,
        ...customDhikrPhrases,
      ];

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
    if (target.isBefore(now)) target = target.add(const Duration(days: 1));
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
    quranFontWeight = settings.quranFontWeight;
    selectedSheikhId = settings.selectedSheikhId;
    selectedOfflineReciterId = settings.selectedOfflineReciterId;
    calcMethod = settings.calculationMethod;
    madhab = settings.madhab;
    cityName = settings.cityName;
    latitude = settings.latitude;
    longitude = settings.longitude;
    hijriOffset = settings.hijriOffset;
    enabledAdhanPrayers = settings.enabledAdhanPrayers;
    fullScreenAdhanEnabled = settings.fullScreenAdhanEnabled;
    favoriteRadioIds = settings.favoriteRadioIds;
    favoriteHadithIds = settings.favoriteHadithIds;
    multiBookmarks = settings.multiBookmarks;
    khatmahPlan = settings.khatmahPlan;
    tasbeehCount = settings.tasbeehCount;
    tasbeehTotal = settings.tasbeehTotal;
    tasbeehPhraseId = settings.tasbeehPhraseId;

    dhikrReminderEnabled = settings.dhikrReminderEnabled;
    dhikrReminderInterval = settings.dhikrReminderInterval;
    dhikrReminderMode = settings.dhikrReminderMode;
    dhikrReminderPhraseIds = settings.dhikrReminderPhraseIds;
    dhikrQuietEnabled = settings.dhikrQuietEnabled;
    dhikrQuietStartHour = settings.dhikrQuietStartHour;
    dhikrQuietEndHour = settings.dhikrQuietEndHour;
    customDhikrPhrases = settings.customDhikrPhrases;

    recalculatePrayers();
    await Future.wait([
      quranRepo.ensureLoaded(),
      mushafCache.init(),
      offlineRepo.refreshAllStatuses(),
    ]);

    _audioSub = audio.playerStateStream.listen((state) {
      isAudioPlaying =
          state.playing && state.processingState != ProcessingState.completed;
      isAudioBuffering = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      if (state.processingState == ProcessingState.completed &&
          audio.activeKind == 'ayah' &&
          _ayahQueueIndex >= 0 &&
          !_isAdvancingAyah) {
        _isAdvancingAyah = true;
        if (_ayahQueueIndex + 1 < _ayahQueue.length) {
          _ayahQueueIndex++;
          playAyahAudio(_ayahQueue[_ayahQueueIndex], selectedOfflineReciter)
              .whenComplete(() => _isAdvancingAyah = false);
        } else if (_ayahQueue.isNotEmpty) {
          final nextPage = _ayahQueue.last.page + 1;
          if (nextPage <= 604) {
            final nextAyahs = quranRepo.getPage(nextPage)?.ayahs ?? const [];
            if (nextAyahs.isNotEmpty) {
              _ayahQueue = nextAyahs;
              _ayahQueueIndex = 0;
              playAyahAudio(_ayahQueue[0], selectedOfflineReciter)
                  .whenComplete(() => _isAdvancingAyah = false);
            } else {
              _isAdvancingAyah = false;
            }
          } else {
            _isAdvancingAyah = false;
          }
        } else {
          _isAdvancingAyah = false;
        }
      }
      notifyListeners();
    });
    _posSub = audio.positionStream.listen((p) {
      audioPosition = p;
      if (audio.activeKind == 'surah' || audio.activeKind == 'ayah') {
        notifyListeners();
      }
    });
    _durSub = audio.durationStream.listen((d) {
      audioDuration = d ?? Duration.zero;
    });

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (DateTime.now().second == 0) recalculatePrayers();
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

  Future<void> setQuranFontWeight(QuranFontWeight w) async {
    quranFontWeight = w;
    await settings.setQuranFontWeight(w);
    notifyListeners();
  }

  Future<void> saveBookmark(Ayah ayah,
      {BookmarkSlot slot = BookmarkSlot.reading}) async {
    final b = QuranBookmark(
      surahId: ayah.surahId,
      surahName: ayah.surahName,
      ayahNumberInSurah: ayah.numberInSurah,
      page: ayah.page,
      juz: ayah.juz,
      hizbQuarter: ayah.hizbQuarter,
      snippet: ayah.text.length > 70 ? '${ayah.text.substring(0, 70)}…' : ayah.text,
    );
    multiBookmarks = multiBookmarks.withSlot(slot, b);
    await settings.setBookmarkSlot(slot, b);
    notifyListeners();
  }

  Future<void> setCity(CityPreset city) async {
    cityName = city.nameAr;
    latitude = city.latitude;
    longitude = city.longitude;
    await settings.setLocation(cityName, latitude, longitude);
    recalculatePrayers();
    await rescheduleAdhanNotifications();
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
      await rescheduleAdhanNotifications();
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
    await rescheduleAdhanNotifications();
    notifyListeners();
  }

  Future<void> setMadhab(Madhab m) async {
    madhab = m;
    await settings.setMadhab(m);
    recalculatePrayers();
    await rescheduleAdhanNotifications();
    notifyListeners();
  }

  Future<void> setSelectedSheikh(String id) async {
    selectedSheikhId = id;
    await settings.setSelectedSheikhId(id);
    notifyListeners();
  }

  Future<void> setSelectedOfflineReciter(String id) async {
    selectedOfflineReciterId = id;
    await settings.setSelectedOfflineReciterId(id);
    notifyListeners();
  }

  Future<void> setFullScreenAdhanEnabled(bool v) async {
    fullScreenAdhanEnabled = v;
    await settings.setFullScreenAdhanEnabled(v);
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
    await rescheduleAdhanNotifications();
    notifyListeners();
  }

  Future<void> rescheduleAdhanNotifications() async {
    await notifications.schedulePrayerNotifications(
      prayers: todayPrayers,
      enabledPrayerIds: enabledAdhanPrayers,
      sheikhId: selectedSheikh.id,
    );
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

  Future<void> toggleFavoriteHadith(String id) async {
    final next = Set<String>.from(favoriteHadithIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    favoriteHadithIds = next;
    await settings.setFavoriteHadithIds(next);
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
      await audio.playAsset('adhan', sheikh.id, sheikh.assetPath,
          label: sheikh.nameAr);
    } catch (_) {
      audioError = 'تعذر تشغيل ملف الأذان.';
      notifyListeners();
    }
  }

  Future<void> playAyahQueue(List<Ayah> ayahs, OfflineReciter reciter,
      {int startIndex = 0}) async {
    if (ayahs.isEmpty) return;
    _ayahQueue = ayahs;
    _ayahQueueIndex = startIndex.clamp(0, ayahs.length - 1);
    await playAyahAudio(_ayahQueue[_ayahQueueIndex], reciter);
  }

  Future<void> playAyahAudio(Ayah ayah, OfflineReciter reciter) async {
    audioError = null;
    final urls = [
      reciter.buildAyahUrl(ayah.surahId, ayah.numberInSurah) ?? '',
      reciter.buildAyahBackupUrl(ayah.globalNumber) ?? '',
    ].where((u) => u.isNotEmpty).toList();
    if (urls.isEmpty) {
      audioError = 'هذا القارئ لا يدعم التلاوة آية بآية.';
      notifyListeners();
      return;
    }
    try {
      await audio.playUrls(
        'ayah',
        '${reciter.id}:${ayah.globalNumber}',
        urls,
        label: '${ayah.surahName} • آية ${toArabicDigits(ayah.numberInSurah)}',
      );
    } catch (_) {
      audioError = 'تعذر تشغيل تلاوة الآية. تأكد من الإنترنت.';
      notifyListeners();
    }
  }

  Future<void> playSurahAudio(Surah surah, OfflineReciter reciter) async {
    audioError = null;
    final local = await offlineRepo.getDownloadedFile(reciter.id, surah.id);
    try {
      if (local != null) {
        await audio.playFile(
          'surah',
          '${reciter.id}:${surah.id}',
          local.path,
          label: '${surah.name} — ${reciter.nameAr}',
        );
      } else {
        await audio.playUrls(
          'surah',
          '${reciter.id}:${surah.id}',
          reciter.buildSurahDownloadUrls(surah.id),
          label: '${surah.name} — ${reciter.nameAr}',
        );
      }
    } catch (_) {
      audioError = 'تعذر تشغيل السورة. تأكد من الإنترنت أو قم بتحميلها.';
      notifyListeners();
    }
  }

  Future<void> playDhikrPhrase(DhikrReminderPhrase phrase) async {
    audioError = null;
    try {
      if (phrase.bundledAsset != null) {
        await audio.playAsset('dhikr', phrase.id, phrase.bundledAsset!,
            label: phrase.shortTitleAr);
      } else if (phrase.audioUrls.isNotEmpty) {
        await audio.playUrls('dhikr', phrase.id, phrase.audioUrls,
            label: phrase.shortTitleAr);
      }
    } catch (_) {
      audioError = 'تعذر تشغيل صوت الذكر.';
      notifyListeners();
    }
  }

  Future<void> stopAudio() async {
    await audio.stop();
    notifyListeners();
  }

  Future<void> updateDhikrReminder({
    bool? enabled,
    int? intervalMinutes,
    DhikrReminderMode? mode,
    List<String>? phraseIds,
    bool? quietEnabled,
    int? quietStartHour,
    int? quietEndHour,
  }) async {
    if (enabled != null) {
      dhikrReminderEnabled = enabled;
      await settings.setDhikrReminderEnabled(enabled);
    }
    if (intervalMinutes != null) {
      dhikrReminderInterval = intervalMinutes;
      await settings.setDhikrReminderInterval(intervalMinutes);
    }
    if (mode != null) {
      dhikrReminderMode = mode;
      await settings.setDhikrReminderMode(mode);
    }
    if (phraseIds != null) {
      dhikrReminderPhraseIds = phraseIds;
      await settings.setDhikrReminderPhraseIds(phraseIds);
    }
    if (quietEnabled != null) {
      dhikrQuietEnabled = quietEnabled;
      await settings.setDhikrQuietEnabled(quietEnabled);
    }
    if (quietStartHour != null) {
      dhikrQuietStartHour = quietStartHour;
      await settings.setDhikrQuietStartHour(quietStartHour);
    }
    if (quietEndHour != null) {
      dhikrQuietEndHour = quietEndHour;
      await settings.setDhikrQuietEndHour(quietEndHour);
    }
    await _rescheduleDhikr();
    notifyListeners();
  }

  Future<void> addCustomDhikrPhrase(String title, String text) async {
    final phrase = DhikrReminderPhrase(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      category: DhikrReminderCategory.custom,
      shortTitleAr: title.trim().isEmpty ? 'ذكر خاص' : title.trim(),
      textAr: text.trim(),
      isCustom: true,
    );
    customDhikrPhrases = [...customDhikrPhrases, phrase];
    await settings.setCustomDhikrPhrases(customDhikrPhrases);
    notifyListeners();
  }

  Future<void> removeCustomDhikrPhrase(String id) async {
    customDhikrPhrases = customDhikrPhrases.where((p) => p.id != id).toList();
    dhikrReminderPhraseIds = dhikrReminderPhraseIds.where((x) => x != id).toList();
    await settings.setCustomDhikrPhrases(customDhikrPhrases);
    await settings.setDhikrReminderPhraseIds(dhikrReminderPhraseIds);
    await _rescheduleDhikr();
    notifyListeners();
  }

  Future<void> _rescheduleDhikr() async {
    final selected = allDhikrReminderPhrases
        .where((p) => dhikrReminderPhraseIds.contains(p.id))
        .toList();
    await notifications.scheduleDhikrReminders(
      enabled: dhikrReminderEnabled,
      intervalMinutes: dhikrReminderInterval,
      phrases: selected.isNotEmpty
          ? (dhikrReminderMode == DhikrReminderMode.single
              ? [selected.first]
              : selected)
          : [],
      quietEnabled: dhikrQuietEnabled,
      quietStartHour: dhikrQuietStartHour,
      quietEndHour: dhikrQuietEndHour,
    );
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
    tasbeehTotal += 1;
    await settings.setTasbeehCount(tasbeehCount);
    await settings.setTasbeehTotal(tasbeehTotal);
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
    _posSub?.cancel();
    _durSub?.cancel();
    audio.dispose();
    mushafCache.dispose();
    offlineRepo.dispose();
    super.dispose();
  }
}

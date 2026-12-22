import 'dart:math' as math;
import 'package:hijri/hijri_calendar.dart';
import '../models/prayer_models.dart';
import '../models/quran_models.dart';

class IslamicEventItem {
  const IslamicEventItem({
    required this.hijriMonth,
    required this.hijriDay,
    required this.titleAr,
    required this.descriptionAr,
  });

  final int hijriMonth;
  final int hijriDay;
  final String titleAr;
  final String descriptionAr;
}

class PrayerCalculator {
  static const double _kaabaLat = 21.422487;
  static const double _kaabaLon = 39.826206;

  static const List<String> hijriMonthsAr = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> gregorianMonthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<IslamicEventItem> islamicEvents = [
    IslamicEventItem(
      hijriMonth: 1,
      hijriDay: 1,
      titleAr: 'رأس السنة الهجرية',
      descriptionAr: 'بداية العام الهجري الجديد وذكرى الهجرة النبوية الشريفة',
    ),
    IslamicEventItem(
      hijriMonth: 1,
      hijriDay: 10,
      titleAr: 'يوم عاشوراء',
      descriptionAr: 'صيامه يكفّر السنة الماضية كما صح عن النبي ﷺ',
    ),
    IslamicEventItem(
      hijriMonth: 3,
      hijriDay: 12,
      titleAr: 'ذكرى المولد النبوي الشريف',
      descriptionAr: 'مولد خير الأنام سيدنا محمد ﷺ',
    ),
    IslamicEventItem(
      hijriMonth: 7,
      hijriDay: 27,
      titleAr: 'ذكرى الإسراء والمعراج',
      descriptionAr: 'رحلة النبي ﷺ من المسجد الحرام إلى المسجد الأقصى',
    ),
    IslamicEventItem(
      hijriMonth: 8,
      hijriDay: 15,
      titleAr: 'ليلة النصف من شعبان',
      descriptionAr: 'من الأيام المباركة التي يُستحب فيها الدعاء والقيام',
    ),
    IslamicEventItem(
      hijriMonth: 9,
      hijriDay: 1,
      titleAr: 'غرة شهر رمضان المبارك',
      descriptionAr: 'بداية شهر الصيام والقيام والقرآن',
    ),
    IslamicEventItem(
      hijriMonth: 9,
      hijriDay: 27,
      titleAr: 'ليلة ٢٧ رمضان',
      descriptionAr: 'من أرجى ليالي الوتر لتحرّي ليلة القدر',
    ),
    IslamicEventItem(
      hijriMonth: 10,
      hijriDay: 1,
      titleAr: 'عيد الفطر المبارك',
      descriptionAr: 'أول أيام شوال وفرحة المسلمين بإتمام الصيام',
    ),
    IslamicEventItem(
      hijriMonth: 12,
      hijriDay: 9,
      titleAr: 'يوم عرفة المبارك',
      descriptionAr: 'خير يوم طلعت عليه الشمس وصيامه يكفّر سنتين',
    ),
    IslamicEventItem(
      hijriMonth: 12,
      hijriDay: 10,
      titleAr: 'عيد الأضحى المبارك',
      descriptionAr: 'يوم النحر الأكبر وفرحة الحجاج والمسلمين',
    ),
  ];

  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;

  static double _julianDate(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static (double, double) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = (357.529 + 0.98560028 * d) % 360.0;
    final q = (280.459 + 0.98564736 * d) % 360.0;
    final l = (q +
            1.915 * math.sin(_degToRad(g)) +
            0.020 * math.sin(_degToRad(2 * g))) %
        360.0;
    final e = 23.439 - 0.00000036 * d;
    final ra = _radToDeg(
          math.atan2(
            math.cos(_degToRad(e)) * math.sin(_degToRad(l)),
            math.cos(_degToRad(l)),
          ),
        ) /
        15.0;
    final decl = _radToDeg(
      math.asin(math.sin(_degToRad(e)) * math.sin(_degToRad(l))),
    );
    var eqT = q / 15.0 - ((ra + 24.0) % 24.0);
    if (eqT > 12) eqT -= 24;
    if (eqT < -12) eqT += 24;
    return (decl, eqT);
  }

  static double _sunHourAngle(double lat, double decl, double angle) {
    final num = math.sin(_degToRad(angle)) -
        math.sin(_degToRad(lat)) * math.sin(_degToRad(decl));
    final den = math.cos(_degToRad(lat)) * math.cos(_degToRad(decl));
    final val = (num / den).clamp(-1.0, 1.0);
    return _radToDeg(math.acos(val));
  }

  static List<PrayerTimeEntry> calculateDayPrayers({
    required double latitude,
    required double longitude,
    required CalculationMethod method,
    required Madhab madhab,
    DateTime? date,
    DateTime? now,
  }) {
    final targetDate = date ?? DateTime.now();
    final refNow = now ?? DateTime.now();
    final tzOffsetHours = targetDate.timeZoneOffset.inMinutes / 60.0;

    final jd =
        _julianDate(targetDate.year, targetDate.month, targetDate.day) -
            longitude / 360.0;
    final (decl, eqTime) = _sunPosition(jd);

    final dhuhr = 12.0 + tzOffsetHours - longitude / 15.0 - eqTime;
    final sunrise = dhuhr - _sunHourAngle(latitude, decl, -0.8333) / 15.0;
    final maghrib = dhuhr + _sunHourAngle(latitude, decl, -0.8333) / 15.0;
    final fajr = dhuhr - _sunHourAngle(latitude, decl, -method.fajrAngle) / 15.0;

    final asrElevation = _radToDeg(
      math.atan2(
        1.0,
        madhab.shadowFactor + math.tan(_degToRad((latitude - decl).abs())),
      ),
    );
    final asr = dhuhr + _sunHourAngle(latitude, decl, asrElevation) / 15.0;

    final isha = method.ishaMinutesAfterMaghrib != null
        ? maghrib + method.ishaMinutesAfterMaghrib! / 60.0
        : dhuhr + _sunHourAngle(latitude, decl, -method.ishaAngle) / 15.0;

    DateTime toDateTime(double hours) {
      var h = hours % 24.0;
      if (h < 0) h += 24.0;
      final totalMinutes = (h * 60.0).round();
      return DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
        (totalMinutes ~/ 60) % 24,
        totalMinutes % 60,
      );
    }

    final raw = <PrayerTimeEntry>[
      PrayerTimeEntry(type: PrayerType.fajr, dateTime: toDateTime(fajr)),
      PrayerTimeEntry(type: PrayerType.sunrise, dateTime: toDateTime(sunrise)),
      PrayerTimeEntry(type: PrayerType.dhuhr, dateTime: toDateTime(dhuhr)),
      PrayerTimeEntry(type: PrayerType.asr, dateTime: toDateTime(asr)),
      PrayerTimeEntry(type: PrayerType.maghrib, dateTime: toDateTime(maghrib)),
      PrayerTimeEntry(type: PrayerType.isha, dateTime: toDateTime(isha)),
    ];

    final nextIdx = raw.indexWhere((e) => e.dateTime.isAfter(refNow));
    return List<PrayerTimeEntry>.generate(
      raw.length,
      (i) => raw[i].copyWith(isNext: i == (nextIdx == -1 ? 0 : nextIdx)),
    );
  }

  static double calculateQiblaBearing(double latitude, double longitude) {
    final lat1 = _degToRad(latitude);
    final lon1 = _degToRad(longitude);
    final lat2 = _degToRad(_kaabaLat);
    final lon2 = _degToRad(_kaabaLon);
    final dLon = lon2 - lon1;
    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    return (_radToDeg(math.atan2(y, x)) + 360.0) % 360.0;
  }

  static int distanceToKaabaKm(double latitude, double longitude) {
    const r = 6371.0;
    final dLat = _degToRad(_kaabaLat - latitude);
    final dLon = _degToRad(_kaabaLon - longitude);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(latitude)) *
            math.cos(_degToRad(_kaabaLat)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return (r * c).round();
  }

  static HijriCalendar getHijriDate({DateTime? date, int dayOffset = 0}) {
    final base = (date ?? DateTime.now()).add(Duration(days: dayOffset));
    return HijriCalendar.fromDate(base);
  }

  static String formatHijriAr({DateTime? date, int dayOffset = 0}) {
    final h = getHijriDate(date: date, dayOffset: dayOffset);
    final monthName = hijriMonthsAr[(h.hMonth - 1).clamp(0, 11)];
    return '${toArabicDigits(h.hDay)} $monthName ${toArabicDigits(h.hYear)} هـ';
  }

  static String formatGregorianAr([DateTime? date]) {
    final d = date ?? DateTime.now();
    return '${toArabicDigits(d.day)} ${gregorianMonthsAr[d.month - 1]} ${toArabicDigits(d.year)}';
  }

  static String formatRemaining(Duration d) {
    final totalSec = d.inSeconds.abs();
    final h = totalSec ~/ 3600;
    final m = (totalSec % 3600) ~/ 60;
    final s = totalSec % 60;
    return '${toArabicDigits(h.toString().padLeft(2, '0'))}:${toArabicDigits(m.toString().padLeft(2, '0'))}:${toArabicDigits(s.toString().padLeft(2, '0'))}';
  }
}

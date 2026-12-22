import 'quran_models.dart';

enum PrayerType {
  fajr('fajr', 'الفجر', true),
  sunrise('sunrise', 'الشروق', false),
  dhuhr('dhuhr', 'الظهر', true),
  asr('asr', 'العصر', true),
  maghrib('maghrib', 'المغرب', true),
  isha('isha', 'العشاء', true);

  const PrayerType(this.id, this.nameAr, this.isAdhanPrayer);
  final String id;
  final String nameAr;
  final bool isAdhanPrayer;
}

class PrayerTimeEntry {
  const PrayerTimeEntry({
    required this.type,
    required this.dateTime,
    this.isNext = false,
  });

  final PrayerType type;
  final DateTime dateTime;
  final bool isNext;

  PrayerTimeEntry copyWith({bool? isNext}) => PrayerTimeEntry(
        type: type,
        dateTime: dateTime,
        isNext: isNext ?? this.isNext,
      );

  String formatted12h() {
    final hour = dateTime.hour;
    final minute = dateTime.minute;
    final period = hour < 12 ? 'ص' : 'م';
    final h12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final minStr = minute.toString().padLeft(2, '0');
    return '${toArabicDigits(h12)}:${toArabicDigits(minStr)} $period';
  }
}

enum CalculationMethod {
  egyptian('egypt', 'الهيئة المصرية العامة للمساحة', 19.5, 17.5, null),
  ummAlQura('makkah', 'أم القرى - مكة المكرمة', 18.5, 0.0, 90),
  mwl('mwl', 'رابطة العالم الإسلامي', 18.0, 17.0, null),
  isna('isna', 'أمريكا الشمالية (ISNA)', 15.0, 15.0, null),
  karachi('karachi', 'جامعة العلوم الإسلامية بكراتشي', 18.0, 18.0, null);

  const CalculationMethod(
    this.id,
    this.nameAr,
    this.fajrAngle,
    this.ishaAngle,
    this.ishaMinutesAfterMaghrib,
  );

  final String id;
  final String nameAr;
  final double fajrAngle;
  final double ishaAngle;
  final int? ishaMinutesAfterMaghrib;

  static CalculationMethod fromId(String? id) =>
      CalculationMethod.values.firstWhere(
        (e) => e.id == id,
        orElse: () => CalculationMethod.egyptian,
      );
}

enum Madhab {
  shafi('shafi', 'الجمهور (الشافعي / المالكي / الحنبلي)', 1),
  hanafi('hanafi', 'الحنفي', 2);

  const Madhab(this.id, this.nameAr, this.shadowFactor);
  final String id;
  final String nameAr;
  final int shadowFactor;

  static Madhab fromId(String? id) => Madhab.values.firstWhere(
        (e) => e.id == id,
        orElse: () => Madhab.shafi,
      );
}

class SheikhMuezzin {
  const SheikhMuezzin({
    required this.id,
    required this.nameAr,
    required this.subtitleAr,
    required this.assetPath,
  });

  final String id;
  final String nameAr;
  final String subtitleAr;
  final String assetPath;
}

const List<SheikhMuezzin> famousSheikhs = [
  SheikhMuezzin(
    id: 'mulla',
    nameAr: 'الشيخ علي أحمد ملا',
    subtitleAr: 'مؤذن المسجد الحرام - مكة المكرمة',
    assetPath: 'assets/audio/adhan_mulla.mp3',
  ),
  SheikhMuezzin(
    id: 'afasy',
    nameAr: 'الشيخ مشاري راشد العفاسي',
    subtitleAr: 'أذان عذب بصوت القارئ مشاري العفاسي',
    assetPath: 'assets/audio/adhan_afasy.mp3',
  ),
  SheikhMuezzin(
    id: 'abdulbasit',
    nameAr: 'الشيخ عبد الباسط عبد الصمد',
    subtitleAr: 'أذان خاشع من تسجيلات الإذاعة المصرية',
    assetPath: 'assets/audio/adhan_abdulbasit.mp3',
  ),
  SheikhMuezzin(
    id: 'bukhari',
    nameAr: 'الشيخ عصام بخاري',
    subtitleAr: 'أذان المسجد النبوي - المدينة المنورة',
    assetPath: 'assets/audio/adhan_bukhari.mp3',
  ),
  SheikhMuezzin(
    id: 'nafees',
    nameAr: 'الشيخ أحمد النفيس',
    subtitleAr: 'نداء الصلاة بصوت الشيخ أحمد النفيس',
    assetPath: 'assets/audio/adhan_nafees.mp3',
  ),
  SheikhMuezzin(
    id: 'qatami',
    nameAr: 'الشيخ ناصر القطامي',
    subtitleAr: 'أذان هادئ ومؤثر بصوت الشيخ ناصر القطامي',
    assetPath: 'assets/audio/adhan_qatami.mp3',
  ),
  SheikhMuezzin(
    id: 'rifat',
    nameAr: 'أذان الأناضول والجامع الأزرق',
    subtitleAr: 'أذان تراثي بصوت القارئ حافظ مصطفى أوزجان',
    assetPath: 'assets/audio/adhan_rifat.mp3',
  ),
];

class CityPreset {
  const CityPreset(this.nameAr, this.latitude, this.longitude);
  final String nameAr;
  final double latitude;
  final double longitude;
}

const List<CityPreset> presetCities = [
  CityPreset('القاهرة، مصر', 30.0444, 31.2357),
  CityPreset('الإسكندرية، مصر', 31.2001, 29.9187),
  CityPreset('مكة المكرمة، السعودية', 21.4225, 39.8262),
  CityPreset('المدينة المنورة، السعودية', 24.4672, 39.6111),
  CityPreset('الرياض، السعودية', 24.7136, 46.6753),
  CityPreset('دبي، الإمارات', 25.2048, 55.2708),
  CityPreset('عمّان، الأردن', 31.9454, 35.9284),
  CityPreset('القدس، فلسطين', 31.7683, 35.2137),
  CityPreset('دمشق، سوريا', 33.5138, 36.2765),
  CityPreset('بيروت، لبنان', 33.8938, 35.5018),
  CityPreset('الدوحة، قطر', 25.2854, 51.5310),
  CityPreset('الكويت، الكويت', 29.3759, 47.9774),
  CityPreset('المنامة، البحرين', 26.2285, 50.5860),
  CityPreset('مسقط، عُمان', 23.5880, 58.3829),
  CityPreset('بغداد، العراق', 33.3152, 44.3661),
  CityPreset('صنعاء، اليمن', 15.3694, 44.1910),
  CityPreset('الخرطوم، السودان', 15.5007, 32.5599),
  CityPreset('طرابلس، ليبيا', 32.8872, 13.1913),
  CityPreset('تونس، تونس', 36.8065, 10.1815),
  CityPreset('الجزائر، الجزائر', 36.7538, 3.0588),
  CityPreset('الرباط، المغرب', 34.0209, -6.8416),
  CityPreset('إسطنبول، تركيا', 41.0082, 28.9784),
  CityPreset('لندن، المملكة المتحدة', 51.5074, -0.1278),
  CityPreset('باريس، فرنسا', 48.8566, 2.3522),
  CityPreset('برلين، ألمانيا', 52.5200, 13.4050),
  CityPreset('كوالالمبور، ماليزيا', 3.1390, 101.6869),
  CityPreset('جاكرتا، إندونيسيا', -6.2088, 106.8456),
  CityPreset('نيويورك، أمريكا', 40.7128, -74.0060),
];

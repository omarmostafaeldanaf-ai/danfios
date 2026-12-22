import 'package:flutter_test/flutter_test.dart';
import 'package:aldanaf/models/quran_models.dart';
import 'package:aldanaf/services/prayer_calculator.dart';
import 'package:aldanaf/models/prayer_models.dart';

void main() {
  test('toArabicDigits converts ASCII digits to Arabic-Indic digits', () {
    expect(toArabicDigits(1234567890), '١٢٣٤٥٦٧٨٩٠');
  });

  test('PrayerCalculator returns 6 daily prayers for Cairo', () {
    final prayers = PrayerCalculator.calculateDayPrayers(
      latitude: 30.0444,
      longitude: 31.2357,
      method: CalculationMethod.egyptian,
      madhab: Madhab.shafi,
      date: DateTime(2026, 6, 15, 10, 0),
      now: DateTime(2026, 6, 15, 10, 0),
    );
    expect(prayers.length, 6);
    expect(prayers.first.type, PrayerType.fajr);
    expect(prayers.last.type, PrayerType.isha);
  });

  test('Qibla bearing for Cairo is approximately 136 degrees', () {
    final bearing = PrayerCalculator.calculateQiblaBearing(30.0444, 31.2357);
    expect(bearing, closeTo(136.0, 2.0));
  });
}

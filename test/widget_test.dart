import 'package:flutter_test/flutter_test.dart';
import 'package:aldanaf/models/adhkar_models.dart';
import 'package:aldanaf/models/dhikr_reminder_models.dart';
import 'package:aldanaf/models/hadith_models.dart';
import 'package:aldanaf/models/hadith_seed_catalog.dart';
import 'package:aldanaf/models/quran_models.dart';

void main() {
  test('Quran & Hadith & Adhkar catalogs parity', () {
    expect(surahCalligraphyGlyph(1), '\uE000\uE001');
    expect(surahCalligraphyGlyph(114), '\uE000\uE114');
    expect(surahCalligraphyGlyph(0), isNull);

    expect(classifyHadithAuthenticity('صحيح البخاري'), HadithAuthenticity.sahih);
    expect(classifyHadithAuthenticity('حسن'), HadithAuthenticity.hasan);
    expect(classifyHadithAuthenticity('ضعيف'), HadithAuthenticity.daif);

    final (sanad, matn) =
        splitSanadAndMatn('عن عمر بن الخطاب قال: «إنما الأعمال بالنيات»');
    expect(sanad, isNotEmpty);
    expect(matn, 'إنما الأعمال بالنيات');

    expect(hadithSeedClusters.length, 12);
    expect(adhkarCatalog.length, 53);
    expect(builtinDhikrReminderPhrases.length, 29);
    expect(offlineReciters.length, 9);
    expect(TafsirBook.values.length, 6);
  });
}

enum AdhkarCategory {
  morning('morning', 'أذكار الصباح', 'من طلوع الفجر حتى الظهر'),
  evening('evening', 'أذكار المساء', 'من العصر حتى مغيب الشفق'),
  sleep('sleep', 'أذكار قبل النوم', 'التحصين والسكينة عند المبيت'),
  wakeUp('wakeup', 'أذكار الاستيقاظ', 'عند القيام من النوم'),
  afterPrayer('after_prayer', 'أذكار بعد الصلاة', 'الأذكار عقب الصلوات المفروضة'),
  mosqueHome('mosque_home', 'المسجد والمنزل', 'الدخول والخروج والطهارة'),
  dua('dua', 'جوامع الدعاء', 'أدعية قرآنية ونبوية مأثورة'),
  travelRelief('travel_relief', 'الهم والسفر والرزق', 'أذكار الكرب والسفر والشفاء');

  const AdhkarCategory(this.id, this.titleAr, this.subtitleAr);
  final String id;
  final String titleAr;
  final String subtitleAr;
}

class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.category,
    required this.titleAr,
    required this.textAr,
    required this.targetCount,
    required this.sourceAr,
  });

  final String id;
  final AdhkarCategory category;
  final String titleAr;
  final String textAr;
  final int targetCount;
  final String sourceAr;
}

class TasbeehPhrase {
  const TasbeehPhrase(this.id, this.textAr, this.defaultTarget);
  final String id;
  final String textAr;
  final int defaultTarget;
}

const List<TasbeehPhrase> tasbeehPhrases = [
  TasbeehPhrase('subhanallah', 'سُبْحَانَ اللَّهِ', 33),
  TasbeehPhrase('alhamdulillah', 'الْحَمْدُ لِلَّهِ', 33),
  TasbeehPhrase('allahuakbar', 'اللَّهُ أَكْبَرُ', 34),
  TasbeehPhrase(
      'lailaha', 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ', 100),
  TasbeehPhrase(
      'istighfar', 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ', 100),
  TasbeehPhrase(
      'salawat', 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', 100),
  TasbeehPhrase('hawqala', 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ', 33),
  TasbeehPhrase('bihamdihi',
      'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ', 100),
];

const List<DhikrItem> adhkarCatalog = [
  // أذكار الصباح
  DhikrItem(
    id: 'm_kursi',
    category: AdhkarCategory.morning,
    titleAr: 'آية الكرسي',
    textAr:
        'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ وَلَا يَئُودُهُ حِفْظُهُمَا وَهُوَ الْعَلِيُّ الْعَظِيمُ',
    targetCount: 1,
    sourceAr: 'سورة البقرة: ٢٥٥ — حرز من الشيطان حتى يمسي',
  ),
  DhikrItem(
    id: 'm_ikhlas',
    category: AdhkarCategory.morning,
    titleAr: 'سورة الإخلاص',
    textAr:
        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ • قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ',
    targetCount: 3,
    sourceAr: 'تكفي من كل شيء مع المعوذتين ثلاثاً',
  ),
  DhikrItem(
    id: 'm_falaq',
    category: AdhkarCategory.morning,
    titleAr: 'سورة الفلق',
    textAr:
        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ • قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِنْ شَرِّ مَا خَلَقَ ۝ وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ',
    targetCount: 3,
    sourceAr: 'تحفظ العبد من الشرور والحسد',
  ),
  DhikrItem(
    id: 'm_nas',
    category: AdhkarCategory.morning,
    titleAr: 'سورة الناس',
    textAr:
        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ • قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ',
    targetCount: 3,
    sourceAr: 'ثلاث مرات صباحاً',
  ),
  DhikrItem(
    id: 'm_asbahna',
    category: AdhkarCategory.morning,
    titleAr: 'أصبحنا وأصبح الملك لله',
    textAr:
        'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ',
    targetCount: 1,
    sourceAr: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'm_sayyid',
    category: AdhkarCategory.morning,
    titleAr: 'سيد الاستغفار',
    textAr:
        'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
    targetCount: 1,
    sourceAr: 'من قالها موقناً بها حين يصبح ومات دخل الجنة',
  ),
  DhikrItem(
    id: 'm_bismillah',
    category: AdhkarCategory.morning,
    titleAr: 'بسم الله الذي لا يضر',
    textAr:
        'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
    targetCount: 3,
    sourceAr: 'لم يضره شيء في يومه',
  ),
  DhikrItem(
    id: 'm_radeet',
    category: AdhkarCategory.morning,
    titleAr: 'الرضا بالله رباً',
    textAr:
        'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
    targetCount: 3,
    sourceAr: 'حق على الله أن يرضيه يوم القيامة',
  ),
  DhikrItem(
    id: 'm_hasbi',
    category: AdhkarCategory.morning,
    titleAr: 'حسبي الله لا إله إلا هو',
    textAr:
        'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
    targetCount: 7,
    sourceAr: 'كفاه الله ما أهمه من أمر الدنيا والآخرة',
  ),
  // أذكار المساء
  DhikrItem(
    id: 'e_kursi',
    category: AdhkarCategory.evening,
    titleAr: 'آية الكرسي',
    textAr:
        'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ وَلَا يَئُودُهُ حِفْظُهُمَا وَهُوَ الْعَلِيُّ الْعَظِيمُ',
    targetCount: 1,
    sourceAr: 'سورة البقرة: ٢٥٥ — حرز من الشيطان حتى يصبح',
  ),
  DhikrItem(
    id: 'e_amsayna',
    category: AdhkarCategory.evening,
    titleAr: 'أمسينا وأمسى الملك لله',
    textAr:
        'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا',
    targetCount: 1,
    sourceAr: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'e_kalimat',
    category: AdhkarCategory.evening,
    titleAr: 'أعوذ بكلمات الله التامات',
    textAr: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
    targetCount: 3,
    sourceAr: 'تحصين المساء',
  ),
  DhikrItem(
    id: 'e_subhan',
    category: AdhkarCategory.evening,
    titleAr: 'سبحان الله وبحمده',
    textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    targetCount: 100,
    sourceAr: 'حُطّت خطاياه وإن كانت مثل زبد البحر',
  ),
  // أذكار قبل النوم
  DhikrItem(
    id: 's_bismika',
    category: AdhkarCategory.sleep,
    titleAr: 'باسمك اللهم أموت وأحيا',
    textAr: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    targetCount: 1,
    sourceAr: 'صحيح البخاري',
  ),
  DhikrItem(
    id: 's_tasbeeh',
    category: AdhkarCategory.sleep,
    titleAr: 'التسبيح قبل النوم',
    textAr: 'سُبْحَانَ اللَّهِ (٣٣) • الْحَمْدُ لِلَّهِ (٣٣) • اللَّهُ أَكْبَرُ (٣٤)',
    targetCount: 1,
    sourceAr: 'وصية النبي ﷺ لفاطمة رضي الله عنها',
  ),
  DhikrItem(
    id: 's_qini',
    category: AdhkarCategory.sleep,
    titleAr: 'اللهم قني عذابك',
    textAr: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
    targetCount: 3,
    sourceAr: 'سنن أبي داود',
  ),
  // أذكار الاستيقاظ
  DhikrItem(
    id: 'w_hamd',
    category: AdhkarCategory.wakeUp,
    titleAr: 'الحمد لله الذي أحيانا',
    textAr:
        'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
    targetCount: 1,
    sourceAr: 'صحيح البخاري',
  ),
  // أذكار بعد الصلاة
  DhikrItem(
    id: 'ap_istighfar',
    category: AdhkarCategory.afterPrayer,
    titleAr: 'الاستغفار بعد السلام',
    textAr:
        'أَسْتَغْفِرُ اللَّهَ (ثلاثاً) • اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
    targetCount: 1,
    sourceAr: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'ap_aenni',
    category: AdhkarCategory.afterPrayer,
    titleAr: 'اللهم أعني على ذكرك',
    textAr:
        'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ، وَشُكْرِكَ، وَحُسْنِ عِبَادَتِكَ',
    targetCount: 1,
    sourceAr: 'سنن أبي داود',
  ),
  // المسجد والمنزل
  DhikrItem(
    id: 'mh_enter',
    category: AdhkarCategory.mosqueHome,
    titleAr: 'دعاء دخول المسجد',
    textAr: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    targetCount: 1,
    sourceAr: 'صحيح مسلم',
  ),
  DhikrItem(
    id: 'mh_exit',
    category: AdhkarCategory.mosqueHome,
    titleAr: 'دعاء الخروج من المنزل',
    textAr:
        'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    targetCount: 1,
    sourceAr: 'سنن أبي داود والترمذي',
  ),
  // جوامع الدعاء
  DhikrItem(
    id: 'd_dunya',
    category: AdhkarCategory.dua,
    titleAr: 'ربنا آتنا في الدنيا حسنة',
    textAr:
        'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    targetCount: 1,
    sourceAr: 'سورة البقرة: ٢٠١',
  ),
  DhikrItem(
    id: 'd_qalb',
    category: AdhkarCategory.dua,
    titleAr: 'يا مقلب القلوب',
    textAr: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
    targetCount: 3,
    sourceAr: 'سنن الترمذي',
  ),
  // الهم والسفر والرزق
  DhikrItem(
    id: 'tr_karb',
    category: AdhkarCategory.travelRelief,
    titleAr: 'دعاء الكرب والهم',
    textAr:
        'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
    targetCount: 3,
    sourceAr: 'دعاء ذي النون — سورة الأنبياء: ٨٧',
  ),
  DhikrItem(
    id: 'tr_rizq',
    category: AdhkarCategory.travelRelief,
    titleAr: 'دعاء الرزق الحلال',
    textAr:
        'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ، وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
    targetCount: 3,
    sourceAr: 'سنن الترمذي',
  ),
];

class DhikrAudioSample {
  const DhikrAudioSample(this.id, this.titleAr, this.subtitleAr, this.assetPath);
  final String id;
  final String titleAr;
  final String subtitleAr;
  final String assetPath;
}

const List<DhikrAudioSample> dhikrAudioSamples = [
  DhikrAudioSample('istighfar_short', 'استغفار قصير', 'أستغفر الله العظيم',
      'assets/audio/dhikr_istighfar_short.mp3'),
  DhikrAudioSample('istighfar_azim', 'سيد الاستغفار / عظيم',
      'أستغفر الله العظيم وأتوب إليه', 'assets/audio/dhikr_istighfar_azim.mp3'),
  DhikrAudioSample('salawat_short', 'الصلاة على النبي ﷺ',
      'اللهم صل وسلم على نبينا محمد', 'assets/audio/dhikr_salawat_short.mp3'),
  DhikrAudioSample('subhan_bihamdihi', 'سبحان الله وبحمده',
      'ذكر خفيف على اللسان ثقيل في الميزان',
      'assets/audio/dhikr_subhan_bihamdihi.mp3'),
  DhikrAudioSample('subhan_bihamdihi_azim', 'سبحان الله العظيم',
      'سبحان الله وبحمده سبحان الله العظيم',
      'assets/audio/dhikr_subhan_bihamdihi_azim.mp3'),
  DhikrAudioSample('baqiyat', 'الباقيات الصالحات',
      'سبحان الله والحمد لله ولا إله إلا الله والله أكبر',
      'assets/audio/dhikr_baqiyat_salihat.mp3'),
  DhikrAudioSample('hawqala', 'الحوقلة', 'لا حول ولا قوة إلا بالله',
      'assets/audio/dhikr_hawqala.mp3'),
  DhikrAudioSample('karb', 'دعاء تفريج الكرب', 'لا إله إلا أنت سبحانك',
      'assets/audio/dhikr_karb_afasy.mp3'),
];

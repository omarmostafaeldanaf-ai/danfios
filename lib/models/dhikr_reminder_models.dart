enum DhikrReminderCategory {
  all('all', 'الكل'),
  salawat('salawat', 'الصلاة على النبي ﷺ'),
  istighfar('istighfar', 'الاستغفار'),
  tasbeeh('tasbeeh', 'التسبيح والتهليل'),
  hawqala('hawqala', 'الحوقلة والتفويض'),
  jawami('jawami', 'جوامع الدعاء'),
  custom('custom', 'أذكاري الخاصة');

  const DhikrReminderCategory(this.id, this.labelAr);
  final String id;
  final String labelAr;
}

enum DhikrReminderMode {
  single('single', 'ذكر واحد ثابت', 'يكرر نفس الذكر المختار في كل مدة'),
  sequence('sequence', 'تناوب متسلسل', 'يتناوب بين الأذكار المختارة بالترتيب');

  const DhikrReminderMode(this.id, this.labelAr, this.descriptionAr);
  final String id;
  final String labelAr;
  final String descriptionAr;

  static DhikrReminderMode fromId(String? id) =>
      DhikrReminderMode.values.firstWhere((e) => e.id == id, orElse: () => DhikrReminderMode.single);
}

class DhikrReminderPhrase {
  const DhikrReminderPhrase({
    required this.id,
    required this.category,
    required this.shortTitleAr,
    required this.textAr,
    this.virtueAr = '',
    this.isCustom = false,
    this.audioReciterAr = '',
    this.audioUrls = const [],
    this.bundledAsset,
  });

  final String id;
  final DhikrReminderCategory category;
  final String shortTitleAr;
  final String textAr;
  final String virtueAr;
  final bool isCustom;
  final String audioReciterAr;
  final List<String> audioUrls;
  final String? bundledAsset;

  bool get hasSheikhAudio => bundledAsset != null || audioUrls.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'id': id,
    'shortTitleAr': shortTitleAr,
    'textAr': textAr,
  };

  factory DhikrReminderPhrase.fromCustomJson(Map<String, dynamic> j) => DhikrReminderPhrase(
    id: (j['id'] as String?) ?? '',
    category: DhikrReminderCategory.custom,
    shortTitleAr: (j['shortTitleAr'] as String?) ?? 'ذكر خاص',
    textAr: (j['textAr'] as String?) ?? '',
    isCustom: true,
  );
}

class DhikrIntervalPreset {
  const DhikrIntervalPreset(this.minutes, this.labelAr);
  final int minutes;
  final String labelAr;
}

const List<DhikrIntervalPreset> dhikrIntervalPresets = [
  DhikrIntervalPreset(5, '٥ دقائق'),
  DhikrIntervalPreset(10, '١٠ دقائق'),
  DhikrIntervalPreset(15, '١٥ دقيقة (ربع ساعة)'),
  DhikrIntervalPreset(20, '٢٠ دقيقة'),
  DhikrIntervalPreset(30, '٣٠ دقيقة (نصف ساعة)'),
  DhikrIntervalPreset(45, '٤٥ دقيقة'),
  DhikrIntervalPreset(60, 'ساعة'),
  DhikrIntervalPreset(120, 'ساعتان'),
];

const List<DhikrReminderPhrase> builtinDhikrReminderPhrases = [
  DhikrReminderPhrase(
    id: 'salawat_short',
    category: DhikrReminderCategory.salawat,
    shortTitleAr: 'الصلاة على النبي ﷺ',
    textAr: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
    virtueAr: 'من صلى عليّ صلاة صلى الله عليه بها عشراً',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/98.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/98.mp3'],
    bundledAsset: 'assets/audio/dhikr_salawat_short.mp3',
  ),
  DhikrReminderPhrase(
    id: 'salawat_ibrahimiyyah',
    category: DhikrReminderCategory.salawat,
    shortTitleAr: 'الصلاة الإبراهيمية',
    textAr: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
    virtueAr: 'أكمل صيغ الصلاة على النبي ﷺ',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/53.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/53.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'salawat_azwaj',
    category: DhikrReminderCategory.salawat,
    shortTitleAr: 'الصلاة على النبي وأزواجه وذريته',
    textAr: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى أَزْوَاجِهِ وَذُرِّيَّتِهِ كَمَا صَلَّيْتَ عَلَى آلِ إِبْرَاهِيمَ، وَبَارِكْ عَلَى مُحَمَّدٍ وَعَلَى أَزْوَاجِهِ وَذُرِّيَّتِهِ كَمَا بَارَكْتَ عَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
    virtueAr: 'صيغة نبوية صحيحة في الصلاة على النبي ﷺ',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/54.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/54.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'salawat_full',
    category: DhikrReminderCategory.salawat,
    shortTitleAr: 'اللهم صل وسلم وبارك عليه',
    textAr: 'اللَّهُمَّ صَلِّ وَسَلِّمْ وَبَارِكْ عَلَى سَيِّدِنَا مُحَمَّدٍ وَعَلَى آلِهِ وَصَحْبِهِ أَجْمَعِينَ',
    virtueAr: 'تُفرّج بها الهموم وتُغفر الذنوب',
  ),
  DhikrReminderPhrase(
    id: 'istighfar_azim',
    category: DhikrReminderCategory.istighfar,
    shortTitleAr: 'أستغفر الله العظيم',
    textAr: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيَّ الْقَيُّومَ وَأَتُوبُ إِلَيْهِ',
    virtueAr: 'غُفرت ذنوبه وإن كان قد فر من الزحف',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/250.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/250.mp3'],
    bundledAsset: 'assets/audio/dhikr_istighfar_azim.mp3',
  ),
  DhikrReminderPhrase(
    id: 'istighfar_short',
    category: DhikrReminderCategory.istighfar,
    shortTitleAr: 'أستغفر الله وأتوب إليه',
    textAr: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
    virtueAr: 'كان النبي ﷺ يستغفر في اليوم أكثر من سبعين مرة',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/96.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/96.mp3'],
    bundledAsset: 'assets/audio/dhikr_istighfar_short.mp3',
  ),
  DhikrReminderPhrase(
    id: 'istighfar_sayyid',
    category: DhikrReminderCategory.istighfar,
    shortTitleAr: 'سيد الاستغفار',
    textAr: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
    virtueAr: 'أفضل صيغ الاستغفار المأثورة',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/79.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/79.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'istighfar_rabbi',
    category: DhikrReminderCategory.istighfar,
    shortTitleAr: 'رب اغفر لي وتب عليّ',
    textAr: 'رَبِّ اغْفِرْ لِي وَتُبْ عَلَيَّ إِنَّكَ أَنْتَ التَّوَّابُ الرَّحِيمُ',
    virtueAr: 'دعاء التوبة والمغفرة الثابت',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/195.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/195.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'hawqala',
    category: DhikrReminderCategory.hawqala,
    shortTitleAr: 'الحوقلة',
    textAr: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ',
    virtueAr: 'كنز من كنوز الجنة وتفويض القوة لله',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/260.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/260.mp3'],
    bundledAsset: 'assets/audio/dhikr_hawqala.mp3',
  ),
  DhikrReminderPhrase(
    id: 'tawakkul_bismillah',
    category: DhikrReminderCategory.hawqala,
    shortTitleAr: 'بسم الله توكلت على الله',
    textAr: 'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    virtueAr: 'يُقال له هُديتَ وكُفيتَ ووُقيتَ',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/16.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/16.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'hasbunallah',
    category: DhikrReminderCategory.hawqala,
    shortTitleAr: 'حسبنا الله ونعم الوكيل',
    textAr: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
    virtueAr: 'ذكر التوكل والسكينة عند الشدائد',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/128.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/128.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'hasbi_allahu',
    category: DhikrReminderCategory.hawqala,
    shortTitleAr: 'حسبي الله لا إله إلا هو',
    textAr: 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
    virtueAr: 'كفاه الله ما أهمه من أمر الدنيا والآخرة',
    audioReciterAr: 'الشيخ مشاري راشد العفاسي',
    audioUrls: ['https://everyayah.com/data/Alafasy_128kbps/009129.mp3', 'https://www.hisnmuslim.com/audio/ar/83.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'hayy_qayyum',
    category: DhikrReminderCategory.hawqala,
    shortTitleAr: 'يا حي يا قيوم برحمتك أستغيث',
    textAr: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
    virtueAr: 'تفويض الشأن كله إلى الله',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/88.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/88.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'bismillah_ladhi',
    category: DhikrReminderCategory.hawqala,
    shortTitleAr: 'بسم الله الذي لا يضر',
    textAr: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
    virtueAr: 'حفظ من كل ضر بإذن الله',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/86.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/86.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'subhan_bihamdihi',
    category: DhikrReminderCategory.tasbeeh,
    shortTitleAr: 'سبحان الله وبحمده',
    textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    virtueAr: 'حطّت خطاياه وإن كانت مثل زبد البحر',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/91.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/91.mp3'],
    bundledAsset: 'assets/audio/dhikr_subhan_bihamdihi.mp3',
  ),
  DhikrReminderPhrase(
    id: 'subhan_bihamdihi_azim',
    category: DhikrReminderCategory.tasbeeh,
    shortTitleAr: 'سبحان الله وبحمده سبحان الله العظيم',
    textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
    virtueAr: 'كلمتان خفيفتان على اللسان ثقيلتان في الميزان',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/256.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/256.mp3'],
    bundledAsset: 'assets/audio/dhikr_subhan_bihamdihi_azim.mp3',
  ),
  DhikrReminderPhrase(
    id: 'baqiyat_salihat',
    category: DhikrReminderCategory.tasbeeh,
    shortTitleAr: 'الباقيات الصالحات',
    textAr: 'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ',
    virtueAr: 'أحب الكلام إلى الله وأثقل ما في الميزان',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/261.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/261.mp3'],
    bundledAsset: 'assets/audio/dhikr_baqiyat_salihat.mp3',
  ),
  DhikrReminderPhrase(
    id: 'tahlil_full',
    category: DhikrReminderCategory.tasbeeh,
    shortTitleAr: 'لا إله إلا الله وحده لا شريك له',
    textAr: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    virtueAr: 'خير ما قلت أنا والنبيون من قبلي',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/92.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/92.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'subhan_adada',
    category: DhikrReminderCategory.tasbeeh,
    shortTitleAr: 'سبحان الله وبحمده عدد خلقه',
    textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ',
    virtueAr: 'أربع كلمات تزن التسبيح الطويل',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/94.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/94.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'subhan_almalik',
    category: DhikrReminderCategory.tasbeeh,
    shortTitleAr: 'سبحان الملك القدوس',
    textAr: 'سُبْحَانَ الْمَلِكِ الْقُدُّوسِ، رَبِّ الْمَلَائِكَةِ وَالرُّوحِ',
    virtueAr: 'تنزيه وتعظيم لله جل جلاله',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/119.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/119.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'dhikr_karb',
    category: DhikrReminderCategory.tasbeeh,
    shortTitleAr: 'دعاء ذي النون',
    textAr: 'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
    virtueAr: 'ما دعا بها مسلم في شيء قط إلا استجاب الله له',
    audioReciterAr: 'الشيخ مشاري راشد العفاسي',
    audioUrls: ['https://everyayah.com/data/Alafasy_128kbps/021087.mp3', 'https://www.hisnmuslim.com/audio/ar/124.mp3'],
    bundledAsset: 'assets/audio/dhikr_karb_afasy.mp3',
  ),
  DhikrReminderPhrase(
    id: 'raditu_billah',
    category: DhikrReminderCategory.jawami,
    shortTitleAr: 'رضيت بالله رباً',
    textAr: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
    virtueAr: 'كان حقاً على الله أن يرضيه يوم القيامة',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/87.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/87.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'dua_aini',
    category: DhikrReminderCategory.jawami,
    shortTitleAr: 'الإعانة على الذكر والشكر',
    textAr: 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
    virtueAr: 'وصية النبي ﷺ لمعاذ بن جبل',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/59.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/59.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'dua_afuw',
    category: DhikrReminderCategory.jawami,
    shortTitleAr: 'اللهم إنك عفو',
    textAr: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
    virtueAr: 'من أجمع الأدعية في طلب العفو',
  ),
  DhikrReminderPhrase(
    id: 'dua_muqallib',
    category: DhikrReminderCategory.jawami,
    shortTitleAr: 'ثبات القلب على الدين',
    textAr: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
    virtueAr: 'أكثر دعاء النبي ﷺ',
  ),
  DhikrReminderPhrase(
    id: 'dua_rabbana_atina',
    category: DhikrReminderCategory.jawami,
    shortTitleAr: 'ربنا آتنا في الدنيا حسنة',
    textAr: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    virtueAr: 'جامع لخير الدنيا والآخرة',
    audioReciterAr: 'الشيخ مشاري راشد العفاسي',
    audioUrls: ['https://everyayah.com/data/Alafasy_128kbps/002201.mp3', 'https://www.hisnmuslim.com/audio/ar/235.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'dua_aafiyah',
    category: DhikrReminderCategory.jawami,
    shortTitleAr: 'سؤال العفو والعافية',
    textAr: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ',
    virtueAr: 'لم يُعط أحد بعد اليقين خيراً من العافية',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/84.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/84.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'dua_walidayn',
    category: DhikrReminderCategory.jawami,
    shortTitleAr: 'الدعاء للوالدين',
    textAr: 'رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ',
    virtueAr: 'بر الوالدين بالدعاء في كل وقت',
    audioReciterAr: 'الشيخ مشاري راشد العفاسي',
    audioUrls: ['https://everyayah.com/data/Alafasy_128kbps/014041.mp3'],
  ),
  DhikrReminderPhrase(
    id: 'dua_rizq',
    category: DhikrReminderCategory.jawami,
    shortTitleAr: 'سعة الرزق والغنى بالحلال',
    textAr: 'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ، وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
    virtueAr: 'دعاء قضاء الدين وكفاية الرزق',
    audioReciterAr: 'الشيخ حمد بن محمد الدريهم',
    audioUrls: ['https://www.hisnmuslim.com/audio/ar/136.mp3', 'https://raw.githubusercontent.com/rn0x/Adhkar-json/main/audio/136.mp3'],
  ),
];
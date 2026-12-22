class HadithItem {
  const HadithItem({
    required this.id,
    required this.collectionAr,
    required this.categoryAr,
    required this.textAr,
    required this.sourceAr,
  });

  final String id;
  final String collectionAr;
  final String categoryAr;
  final String textAr;
  final String sourceAr;
}

const List<String> hadithCategories = [
  'الكل',
  'الأربعون النووية',
  'الأخلاق والآداب',
  'الصلاة والعبادات',
  'الذكر والدعاء',
  'القرآن والعلم',
];

const List<HadithItem> curatedHadiths = [
  HadithItem(
    id: 'h1',
    collectionAr: 'الأربعون النووية',
    categoryAr: 'الأربعون النووية',
    textAr:
        'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى، فَمَنْ كَانَتْ هِجْرَتُهُ إِلَى اللهِ وَرَسُولِهِ فَهِجْرَتُهُ إِلَى اللهِ وَرَسُولِهِ.',
    sourceAr: 'متفق عليه (البخاري ومسلم)',
  ),
  HadithItem(
    id: 'h2',
    collectionAr: 'الأربعون النووية',
    categoryAr: 'الأربعون النووية',
    textAr:
        'بُنِيَ الإِسْلاَمُ عَلَى خَمْسٍ: شَهَادَةِ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَأَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، وَإِقَامِ الصَّلاَةِ، وَإِيتَاءِ الزَّكَاةِ، وَالْحَجِّ، وَصَوْمِ رَمَضَانَ.',
    sourceAr: 'متفق عليه (البخاري ومسلم)',
  ),
  HadithItem(
    id: 'h3',
    collectionAr: 'صحيح البخاري',
    categoryAr: 'القرآن والعلم',
    textAr: 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ.',
    sourceAr: 'رواه البخاري',
  ),
  HadithItem(
    id: 'h4',
    collectionAr: 'صحيح البخاري',
    categoryAr: 'الذكر والدعاء',
    textAr:
        'كَلِمَتَانِ خَفِيفَتَانِ عَلَى اللِّسَانِ، ثَقِيلَتَانِ فِي الْمِيزَانِ، حَبِيبَتَانِ إِلَى الرَّحْمَنِ: سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ.',
    sourceAr: 'متفق عليه (البخاري ومسلم)',
  ),
  HadithItem(
    id: 'h5',
    collectionAr: 'صحيح مسلم',
    categoryAr: 'الأخلاق والآداب',
    textAr:
        'لاَ يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ.',
    sourceAr: 'متفق عليه (البخاري ومسلم)',
  ),
  HadithItem(
    id: 'h6',
    collectionAr: 'صحيح مسلم',
    categoryAr: 'الذكر والدعاء',
    textAr:
        'أَحَبُّ الْكَلَامِ إِلَى اللَّهِ أَرْبَعٌ: سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ.',
    sourceAr: 'رواه مسلم',
  ),
  HadithItem(
    id: 'h7',
    collectionAr: 'صحيح مسلم',
    categoryAr: 'الصلاة والعبادات',
    textAr:
        'أَقْرَبُ مَا يَكُونُ الْعَبْدُ مِنْ رَبِّهِ وَهُوَ سَاجِدٌ، فَأَكْثِرُوا الدُّعَاءَ.',
    sourceAr: 'رواه مسلم',
  ),
  HadithItem(
    id: 'h8',
    collectionAr: 'الأربعون النووية',
    categoryAr: 'الأخلاق والآداب',
    textAr: 'مِنْ حُسْنِ إِسْلَامِ الْمَرْءِ تَرْكُهُ مَا لَا يَعْنِيهِ.',
    sourceAr: 'رواه الترمذي',
  ),
  HadithItem(
    id: 'h9',
    collectionAr: 'صحيح مسلم',
    categoryAr: 'القرآن والعلم',
    textAr:
        'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ.',
    sourceAr: 'رواه مسلم',
  ),
  HadithItem(
    id: 'h10',
    collectionAr: 'صحيح البخاري',
    categoryAr: 'الصلاة والعبادات',
    textAr:
        'الصَّلَوَاتُ الْخَمْسُ، وَالْجُمُعَةُ إِلَى الْجُمُعَةِ، كَفَّارَاتٌ لِمَا بَيْنَهُنَّ مَا لَمْ تُغْشَ الْكَبَائِرُ.',
    sourceAr: 'رواه مسلم',
  ),
  HadithItem(
    id: 'h11',
    collectionAr: 'الأربعون النووية',
    categoryAr: 'الأخلاق والآداب',
    textAr: 'الدِّينُ النَّصِيحَةُ.',
    sourceAr: 'رواه مسلم',
  ),
  HadithItem(
    id: 'h12',
    collectionAr: 'صحيح الترمذي',
    categoryAr: 'الذكر والدعاء',
    textAr:
        'الْبَخِيلُ الَّذِي مَنْ ذُكِرْتُ عِنْدَهُ فَلَمْ يُصَلِّ عَلَيَّ.',
    sourceAr: 'رواه الترمذي',
  ),
  HadithItem(
    id: 'h13',
    collectionAr: 'صحيح مسلم',
    categoryAr: 'الأخلاق والآداب',
    textAr: 'الْكَلِمَةُ الطَّيِّبَةُ صَدَقَةٌ.',
    sourceAr: 'متفق عليه (البخاري ومسلم)',
  ),
  HadithItem(
    id: 'h14',
    collectionAr: 'الأربعون النووية',
    categoryAr: 'الأربعون النووية',
    textAr:
        'اتَّقِ اللَّهَ حَيْثُمَا كُنْتَ، وَأَتْبِعِ السَّيِّئَةَ الْحَسَنَةَ تَمْحُهَا، وَخَالِقِ النَّاسَ بِخُلُقٍ حَسَنٍ.',
    sourceAr: 'رواه الترمذي',
  ),
  HadithItem(
    id: 'h15',
    collectionAr: 'صحيح مسلم',
    categoryAr: 'الصلاة والعبادات',
    textAr:
        'مَنْ صَلَّى عَلَيَّ صَلَاةً صَلَّى اللَّهُ عَلَيْهِ بِهَا عَشْرًا.',
    sourceAr: 'رواه مسلم',
  ),
];

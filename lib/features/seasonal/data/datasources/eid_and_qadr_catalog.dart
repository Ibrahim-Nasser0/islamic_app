import '../../domain/entities/seasonal_entities.dart';

/// Authentic non-audio Ramadan Last-10 & Eid textual content (Arabic sacred text preserved).
class EidAndQadrCatalog {
  const EidAndQadrCatalog._();

  static const String laylatulQadrDua =
      'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي';

  static const String laylatulQadrDuaRefAr = 'رواه الترمذي وابن ماجه عن عائشة رضي الله عنها';
  static const String laylatulQadrDuaRefEn =
      'Narrated by At-Tirmidhi & Ibn Majah from Aishah (RA)';

  static const String eidTakbeeratArabic =
      'اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ، لَا إِلَهَ إِلَّا اللَّهُ، '
      'اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ وَلِلَّهِ الْحَمْدُ.\n'
      'اللَّهُ أَكْبَرُ كَبِيرًا، وَالْحَمْدُ لِلَّهِ كَثِيرًا، وَسُبْحَانَ اللَّهِ بُكْرَةً وَأَصِيلًا، '
      'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ، صَدَقَ وَعْدَهُ، وَنَصَرَ عَبْدَهُ، وَأَعَزَّ جُنْدَهُ، وَهَزَمَ الْأَحْزَابَ وَحْدَهُ.';

  static const List<SeasonalChecklistItem> lastTenDevotions = [
    SeasonalChecklistItem(
      id: 'qadr_qiyam',
      titleAr: 'صلاة القيام والتهجد في الثلث الأخير',
      titleEn: 'Night prayer (Qiyam & Tahajjud) in the last third',
    ),
    SeasonalChecklistItem(
      id: 'qadr_dua',
      titleAr: 'الإكثار من دعاء العفو والعتق من النار',
      titleEn: 'Frequent repetition of the Laylat al-Qadr forgiveness Dua',
      arabicNote: laylatulQadrDua,
    ),
    SeasonalChecklistItem(
      id: 'qadr_quran',
      titleAr: 'ختم الوِرد القرآني ومضاعفة التلاوة',
      titleEn: 'Completing daily Quran Wird & extra recitation',
    ),
    SeasonalChecklistItem(
      id: 'qadr_sadaqah',
      titleAr: 'إخراج صدقة يومية في العشر الأواخر',
      titleEn: 'Giving daily charity during the Last 10 Nights',
    ),
    SeasonalChecklistItem(
      id: 'qadr_itikaf',
      titleAr: 'ملازمة الذكر والاستغفار وقت السحر',
      titleEn: 'Remembrance and Istighfar before Fajr (Suhoor time)',
    ),
  ];

  static List<SeasonalChecklistItem> eidSunnahs({required bool isAlFitr}) {
    return [
      const SeasonalChecklistItem(
        id: 'eid_ghusl',
        titleAr: 'الاغتسال والتطيب ولبس أحسن الثياب',
        titleEn: 'Ghusl, applying perfume & wearing one\'s best clothes',
      ),
      if (isAlFitr)
        const SeasonalChecklistItem(
          id: 'eid_fitr_dates',
          titleAr: 'أكل تمرات وتراً قبل الخروج لصلاة العيد',
          titleEn: 'Eating an odd number of dates before Eid al-Fitr prayer',
        )
      else
        const SeasonalChecklistItem(
          id: 'eid_adha_fast',
          titleAr: 'تأخير الأكل حتى بعد الصلاة والأضحية',
          titleEn: 'Delaying breakfast until after Eid al-Adha prayer/Udhiyah',
        ),
      if (isAlFitr)
        const SeasonalChecklistItem(
          id: 'eid_zakat_fitr',
          titleAr: 'إخراج زكاة الفطر قبل صلاة العيد',
          titleEn: 'Ensuring Zakat al-Fitr is fulfilled before Eid prayer',
        ),
      const SeasonalChecklistItem(
        id: 'eid_takbeer',
        titleAr: 'التكبير والجهر به عند الخروج وحتى الصلاة',
        titleEn: 'Reciting Takbeer until Eid prayer begins',
      ),
      const SeasonalChecklistItem(
        id: 'eid_route',
        titleAr: 'الذهاب لصلاة العيد من طريق والعودة من آخر',
        titleEn: 'Taking one route to Eid prayer and returning by another',
      ),
      const SeasonalChecklistItem(
        id: 'eid_kinship',
        titleAr: 'تهنئة الأهل وصلة الرحم: «تقبل الله منا ومنكم»',
        titleEn: 'Visiting kin & congratulating others: Taqabbal Allahu minna wa minkum',
      ),
    ];
  }
}

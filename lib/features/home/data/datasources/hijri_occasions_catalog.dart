import 'package:equatable/equatable.dart';

enum HijriOccasionKind {
  majorSeason,
  sacredDay,
  whiteDays,
  weeklyFasting,
}

class HijriOccasion extends Equatable {
  final String id;
  final String titleAr;
  final String titleEn;
  final HijriOccasionKind kind;

  const HijriOccasion({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.kind,
  });

  String titleFor(String languageCode) =>
      languageCode == 'ar' ? titleAr : titleEn;

  @override
  List<Object?> get props => [id, titleAr, titleEn, kind];
}

/// Static offline catalog of sacred Hijri dates, seasons, and Sunnah fasting days.
class HijriOccasionsCatalog {
  const HijriOccasionsCatalog._();

  static List<HijriOccasion> getOccasions({
    required int hMonth,
    required int hDay,
    required int weekday,
  }) {
    final List<HijriOccasion> list = [];
    final isEidOrTashreeq = (hMonth == 10 && hDay == 1) ||
        (hMonth == 12 && hDay >= 10 && hDay <= 13);

    if (hMonth == 1 && hDay == 1) {
      list.add(const HijriOccasion(
        id: 'new_year',
        titleAr: 'رأس السنة الهجرية',
        titleEn: 'Islamic New Year',
        kind: HijriOccasionKind.sacredDay,
      ));
    } else if (hMonth == 1 && hDay == 9) {
      list.add(const HijriOccasion(
        id: 'tasua',
        titleAr: 'يوم تاسوعاء',
        titleEn: 'Tasu\'a',
        kind: HijriOccasionKind.sacredDay,
      ));
    } else if (hMonth == 1 && hDay == 10) {
      list.add(const HijriOccasion(
        id: 'ashura',
        titleAr: 'يوم عاشوراء',
        titleEn: 'Day of Ashura',
        kind: HijriOccasionKind.sacredDay,
      ));
    } else if (hMonth == 7 && hDay == 1) {
      list.add(const HijriOccasion(
        id: 'rajab_start',
        titleAr: 'غرة شهر رجب',
        titleEn: 'Start of Rajab',
        kind: HijriOccasionKind.sacredDay,
      ));
    } else if (hMonth == 8 && hDay == 15) {
      list.add(const HijriOccasion(
        id: 'mid_shaban',
        titleAr: 'النصف من شعبان',
        titleEn: 'Mid-Sha\'ban',
        kind: HijriOccasionKind.sacredDay,
      ));
    } else if (hMonth == 9) {
      list.add(HijriOccasion(
        id: hDay >= 21 ? 'ramadan_last_ten' : 'ramadan',
        titleAr: hDay >= 21 ? 'العشر الأواخر من رمضان' : 'شهر رمضان المبارك',
        titleEn: hDay >= 21 ? 'Last 10 Nights of Ramadan' : 'Blessed Ramadan',
        kind: HijriOccasionKind.majorSeason,
      ));
    } else if (hMonth == 10 && hDay == 1) {
      list.add(const HijriOccasion(
        id: 'eid_fitr',
        titleAr: 'عيد الفطر المبارك',
        titleEn: 'Eid al-Fitr',
        kind: HijriOccasionKind.majorSeason,
      ));
    } else if (hMonth == 12 && hDay >= 1 && hDay <= 8) {
      list.add(const HijriOccasion(
        id: 'dhul_hijjah_10',
        titleAr: 'العشر الأوائل من ذي الحجة',
        titleEn: 'First 10 of Dhu al-Hijjah',
        kind: HijriOccasionKind.sacredDay,
      ));
    } else if (hMonth == 12 && hDay == 9) {
      list.add(const HijriOccasion(
        id: 'arafah',
        titleAr: 'يوم عرفة',
        titleEn: 'Day of Arafah',
        kind: HijriOccasionKind.majorSeason,
      ));
    } else if (hMonth == 12 && hDay == 10) {
      list.add(const HijriOccasion(
        id: 'eid_adha',
        titleAr: 'عيد الأضحى المبارك',
        titleEn: 'Eid al-Adha',
        kind: HijriOccasionKind.majorSeason,
      ));
    } else if (hMonth == 12 && hDay >= 11 && hDay <= 13) {
      list.add(const HijriOccasion(
        id: 'tashreeq',
        titleAr: 'أيام التشريق',
        titleEn: 'Days of Tashreeq',
        kind: HijriOccasionKind.sacredDay,
      ));
    }

    if ((hDay == 13 || hDay == 14 || hDay == 15) &&
        !isEidOrTashreeq &&
        hMonth != 9) {
      list.add(const HijriOccasion(
        id: 'white_days',
        titleAr: 'الأيام البيض',
        titleEn: 'White Days (Ayyam al-Bid)',
        kind: HijriOccasionKind.whiteDays,
      ));
    }

    if ((weekday == DateTime.monday || weekday == DateTime.thursday) &&
        !isEidOrTashreeq &&
        hMonth != 9) {
      list.add(HijriOccasion(
        id: weekday == DateTime.monday ? 'sunnah_mon' : 'sunnah_thu',
        titleAr: weekday == DateTime.monday ? 'صيام الإثنين' : 'صيام الخميس',
        titleEn:
            weekday == DateTime.monday ? 'Monday Fasting' : 'Thursday Fasting',
        kind: HijriOccasionKind.weeklyFasting,
      ));
    }

    return list;
  }
}

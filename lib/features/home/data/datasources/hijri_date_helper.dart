/// Bidirectional Gregorian <-> Islamic Hijri converter with moon-sighting offset support.
class HijriDateHelper {
  HijriDateHelper._();

  static const List<String> _gregorianMonthsAr = [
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

  static const List<String> _gregorianMonthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _hijriMonthsAr = [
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

  static const List<String> _hijriMonthsEn = [
    'Muharram',
    'Safar',
    'Rabi\' al-Awwal',
    'Rabi\' al-Thani',
    'Jumada al-Ula',
    'Jumada al-Akhirah',
    'Rajab',
    'Sha\'ban',
    'Ramadan',
    'Shawwal',
    'Dhu al-Qi\'dah',
    'Dhu al-Hijjah',
  ];

  static String monthNameAr(int hMonth) =>
      _hijriMonthsAr[(hMonth - 1).clamp(0, 11)];

  static String monthNameEn(int hMonth) =>
      _hijriMonthsEn[(hMonth - 1).clamp(0, 11)];

  /// Calculates Hijri date from Gregorian date applying [dayOffset] (-2..+2).
  static ({int day, int month, int year, String formattedAr, String formattedEn})
      getHijriDate(DateTime gregorian, {int dayOffset = 0}) {
    final adjusted = DateTime(
      gregorian.year,
      gregorian.month,
      gregorian.day + dayOffset,
    );
    int day = adjusted.day;
    int month = adjusted.month;
    int year = adjusted.year;

    int m = month;
    int y = year;
    if (m < 3) {
      y -= 1;
      m += 12;
    }

    int a = (y / 100).floor();
    int b = 2 - a + (a / 4).floor();
    int jd = (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524;

    int l = jd - 1948440 + 10632;
    int n = ((l - 1) / 10631).floor();
    l = l - 10631 * n + 354;
    int j = ((10985 - l) / 5316).floor() * ((50 * l) / 17719).floor() +
        (l / 5670).floor() * ((43 * l) / 15238).floor();
    l = l -
        ((30 - j) / 15).floor() * ((17719 * j) / 50).floor() -
        (j / 16).floor() * ((15238 * j) / 43).floor() +
        29;
    int hMonth = ((24 * l) / 709).floor();
    int hDay = l - ((709 * hMonth) / 24).floor();
    int hYear = 30 * n + j - 30;

    final mNameAr = monthNameAr(hMonth);
    final mNameEn = monthNameEn(hMonth);

    return (
      day: hDay,
      month: hMonth,
      year: hYear,
      formattedAr: '$hDay $mNameAr $hYear هـ',
      formattedEn: '$hDay $mNameEn $hYear AH',
    );
  }

  /// Converts a Hijri date back to local Gregorian noon DateTime applying inverse [dayOffset].
  static DateTime hijriToGregorian(
    int hYear,
    int hMonth,
    int hDay, {
    int dayOffset = 0,
  }) {
    final jd = ((11 * hYear + 3) / 30).floor() +
        354 * hYear +
        30 * hMonth -
        ((hMonth - 1) / 2).floor() +
        hDay +
        1948440 -
        385;

    var l = jd + 68569;
    final n = (4 * l) ~/ 146097;
    l = l - (146097 * n + 3) ~/ 4;
    final i = (4000 * (l + 1)) ~/ 1461001;
    l = l - (1461 * i) ~/ 4 + 31;
    final j = (80 * l) ~/ 2447;
    final gDay = l - (2447 * j) ~/ 80;
    l = j ~/ 11;
    final gMonth = j + 2 - 12 * l;
    final gYear = 100 * (n - 49) + i + l;

    return DateTime(gYear, gMonth, gDay - dayOffset, 12);
  }

  /// Returns whether the Hijri month has 29 or 30 days under exact arithmetic conversion.
  static int getHijriMonthLength(
    int hYear,
    int hMonth, {
    int dayOffset = 0,
  }) {
    final probe = hijriToGregorian(hYear, hMonth, 30, dayOffset: dayOffset);
    final back = getHijriDate(probe, dayOffset: dayOffset);
    return (back.year == hYear && back.month == hMonth && back.day == 30)
        ? 30
        : 29;
  }

  /// Formats the Gregorian span covered by a Hijri month without intl locale-init dependency.
  static String getGregorianSpanLabel(
    int hYear,
    int hMonth, {
    required String locale,
    int dayOffset = 0,
  }) {
    final length = getHijriMonthLength(hYear, hMonth, dayOffset: dayOffset);
    final first = hijriToGregorian(hYear, hMonth, 1, dayOffset: dayOffset);
    final last = hijriToGregorian(hYear, hMonth, length, dayOffset: dayOffset);
    final months = locale == 'ar' ? _gregorianMonthsAr : _gregorianMonthsEn;
    final startStr = '${months[first.month - 1]} ${first.year}';
    final endStr = '${months[last.month - 1]} ${last.year}';
    if (first.month == last.month && first.year == last.year) {
      return startStr;
    }
    return '$startStr — $endStr';
  }
}

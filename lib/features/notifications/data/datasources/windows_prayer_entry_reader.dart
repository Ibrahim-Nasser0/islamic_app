/// Normalizes prayer entry & payload maps from [PrayerSchedulePayloadBuilder] and test mocks.
class WindowsPrayerEntryReader {
  const WindowsPrayerEntryReader._();

  static int epochMillis(Map<String, dynamic> entry) =>
      ((entry['adhanAtMillis'] ?? entry['epochMillis']) as num?)?.toInt() ?? 0;

  static int postCheckinMillis(Map<String, dynamic> entry) =>
      ((entry['postAtMillis'] ?? entry['postCheckinEpochMillis']) as num?)?.toInt() ?? 0;

  static int preAtMillis(Map<String, dynamic> entry, int offsetMin) {
    final explicit = (entry['preAtMillis'] as num?)?.toInt();
    if (explicit != null && explicit > 0) return explicit;
    final adhan = epochMillis(entry);
    return adhan > 0 ? adhan - offsetMin * 60000 : 0;
  }

  static String name(Map<String, dynamic> entry, {required bool isAr}) {
    final raw = isAr ? (entry['titleAr'] ?? entry['nameAr']) : (entry['titleEn'] ?? entry['nameEn']);
    return raw?.toString() ?? entry['prayerKey']?.toString() ?? '';
  }

  static String dateKey(Map<String, dynamic> entry, DateTime fallback) =>
      entry['dateKey']?.toString() ??
      '${fallback.year}-${fallback.month.toString().padLeft(2, '0')}-${fallback.day.toString().padLeft(2, '0')}';

  static String? stringFlag(Map<String, dynamic> map, String primary, String legacy) =>
      (map[primary] ?? map[legacy])?.toString();

  static bool boolFlag(Map<String, dynamic> map, String primary, String legacy) =>
      (map[primary] ?? map[legacy]) == true;

  static int intFlag(Map<String, dynamic> map, String primary, String legacy, int fallback) =>
      ((map[primary] ?? map[legacy]) as num?)?.toInt() ?? fallback;
}

import '../../../azkar/data/datasources/azkar_evening_data.dart';
import '../../../azkar/data/datasources/azkar_morning_data.dart';
import '../../../azkar/domain/entities/dhikr_item.dart';

/// Pure payload builder for morning & evening Azkar platform schedules and previews.
class AzkarSchedulePayloadBuilder {
  static const int morningHour = 7;
  static const int morningMinute = 0;
  static const int eveningHour = 17;
  static const int eveningMinute = 0;

  const AzkarSchedulePayloadBuilder();

  Map<String, dynamic> buildSchedulePayload({
    required bool enabled,
    required String languageCode,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final triggers = <Map<String, dynamic>>[];

    for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
      final base = referenceNow.add(Duration(days: dayOffset));
      final morningTime =
          DateTime(base.year, base.month, base.day, morningHour, morningMinute);
      if (morningTime.isAfter(referenceNow)) {
        triggers.add({
          'id': 3000 + (dayOffset * 2),
          'categoryId': 'morning',
          'atMillis': morningTime.millisecondsSinceEpoch,
        });
      }

      final eveningTime =
          DateTime(base.year, base.month, base.day, eveningHour, eveningMinute);
      if (eveningTime.isAfter(referenceNow)) {
        triggers.add({
          'id': 3000 + (dayOffset * 2) + 1,
          'categoryId': 'evening',
          'atMillis': eveningTime.millisecondsSinceEpoch,
        });
      }
    }

    return {
      'enabled': enabled,
      'languageCode': languageCode,
      'morningHour': morningHour,
      'morningMinute': morningMinute,
      'eveningHour': eveningHour,
      'eveningMinute': eveningMinute,
      'triggers': triggers,
      'morningItems': AzkarMorningData.items.map(_serializeDhikr).toList(),
      'eveningItems': AzkarEveningData.items.map(_serializeDhikr).toList(),
    };
  }

  Map<String, dynamic> buildPreviewPayload({
    required String categoryId,
    required String languageCode,
  }) {
    final items = categoryId == 'evening'
        ? AzkarEveningData.items
        : AzkarMorningData.items;
    return {
      'categoryId': categoryId,
      'languageCode': languageCode,
      'items': items.map(_serializeDhikr).toList(),
    };
  }

  Map<String, dynamic> _serializeDhikr(DhikrItem item) => {
        'id': item.id,
        'arabicText': item.arabicText,
        'targetCount': item.targetCount,
        'fadl': item.fadl,
        'reference': item.reference,
      };
}

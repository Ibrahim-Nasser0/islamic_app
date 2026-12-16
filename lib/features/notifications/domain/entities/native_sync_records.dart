import 'package:equatable/equatable.dart';

/// Pending dhikr counter update produced by a native lockscreen or overlay session.
class NativeDhikrUpdate extends Equatable {
  final String categoryId;
  final String dhikrId;
  final int remaining;

  const NativeDhikrUpdate({
    required this.categoryId,
    required this.dhikrId,
    required this.remaining,
  });

  static NativeDhikrUpdate? tryFromMap(Map<dynamic, dynamic> raw) {
    final categoryId = raw['categoryId'] as String?;
    final dhikrId = raw['dhikrId'] as String?;
    final remaining = (raw['remaining'] as num?)?.toInt();
    if (categoryId == null || dhikrId == null || remaining == null) {
      return null;
    }
    return NativeDhikrUpdate(
      categoryId: categoryId,
      dhikrId: dhikrId,
      remaining: remaining,
    );
  }

  @override
  List<Object?> get props => [categoryId, dhikrId, remaining];
}

/// Pending prayer check-in recorded directly from a post-prayer notification action.
class NativePrayerCheckin extends Equatable {
  final String dateKey;
  final String prayerKey;

  const NativePrayerCheckin({
    required this.dateKey,
    required this.prayerKey,
  });

  static NativePrayerCheckin? tryFromMap(Map<dynamic, dynamic> raw) {
    final dateKey = raw['dateKey']?.toString();
    final prayerKey = raw['prayerKey']?.toString();
    if (dateKey == null ||
        dateKey.isEmpty ||
        prayerKey == null ||
        prayerKey.isEmpty) {
      return null;
    }
    return NativePrayerCheckin(dateKey: dateKey, prayerKey: prayerKey);
  }

  @override
  List<Object?> get props => [dateKey, prayerKey];
}

/// Pending route deep-link emitted by a native lockscreen or notification tap.
class NativeLaunchRoute extends Equatable {
  final String route;
  final Map<String, dynamic>? args;

  const NativeLaunchRoute({required this.route, this.args});

  static NativeLaunchRoute? tryFromMap(Map<dynamic, dynamic> raw) {
    final route = raw['route'] as String?;
    if (route == null || route.isEmpty) return null;
    final rawArgs = raw['args'];
    return NativeLaunchRoute(
      route: route,
      args: rawArgs is Map ? Map<String, dynamic>.from(rawArgs) : null,
    );
  }

  Map<String, dynamic> toMap() => {'route': route, 'args': args};

  @override
  List<Object?> get props => [route, args];
}

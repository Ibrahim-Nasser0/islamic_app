import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/errors/failure.dart';
import 'package:islamic_app/features/home/data/datasources/location_service.dart';
import 'package:islamic_app/features/home/domain/entities/daily_prayer_schedule.dart';
import 'package:islamic_app/features/home/domain/repositories/prayer_repository.dart';
import 'package:islamic_app/features/home/presentation/cubit/prayer_times_cubit.dart';
import 'package:islamic_app/features/home/presentation/cubit/prayer_times_state.dart';

import 'helpers/home_layout_fakes.dart';

class _FailingPrayerRepository implements PrayerRepository {
  @override
  Future<Either<Failure, DailyPrayerSchedule>> getDailyPrayerSchedule({
    double? latitude,
    double? longitude,
    String? nameAr,
    String? nameEn,
    DateTime? date,
    int hijriDayOffset = 0,
  }) async =>
      const Left(CacheFailure('calc error', message: 'Schedule unavailable'));

  @override
  Future<Either<Failure, LocationAcquireResult>> detectCurrentLocation({
    bool requestPermission = true,
  }) async =>
      const Left(CacheFailure('gps error', message: 'GPS timeout'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PrayerTimesCubit', () {
    test('loads schedule, emits countdown ticks, and formats durations cleanly',
        () async {
      final cubit = PrayerTimesCubit(FakePrayerRepository());
      await cubit.loadPrayerTimes();

      expect(cubit.state, isA<PrayerTimesLoaded>());
      final loaded = cubit.state as PrayerTimesLoaded;
      expect(loaded.schedule.prayers.length, 6);
      expect(loaded.formattedRemainingTime, '01:45:12');

      expect(
        PrayerTimesCubit.formatCountdown(const Duration(seconds: -5)),
        '00:00:00',
      );
      await cubit.close();
    });

    test('emits PrayerTimesError cleanly when repository returns Failure',
        () async {
      final cubit = PrayerTimesCubit(_FailingPrayerRepository());
      await cubit.loadPrayerTimes();

      expect(cubit.state, const PrayerTimesError('Schedule unavailable'));
      await cubit.close();
    });
  });
}

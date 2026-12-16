import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../azkar/data/datasources/azkar_local_data_source.dart';
import '../../../azkar/presentation/cubit/timed_azkar_cubit.dart';
import '../../../azkar/views/widgets/desktop/azkar_desktop_tab_layout.dart';
import '../../../azkar/views/widgets/mobile/azkar_mobile_tab_layout.dart';
import '../../../azkar/views/widgets/tablet/azkar_tablet_tab_layout.dart';
import 'azkar_tab_category_tile.dart';

/// Tab 2: Adaptive Azkar Hub (Mobile vertical · Tablet grid · Desktop live Master-Detail).
class AzkarTabView extends StatelessWidget {
  const AzkarTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      AzkarTabCategoryItem('morning', 'azkar_morning'.tr(), '8', Icons.wb_sunny_rounded),
      AzkarTabCategoryItem('evening', 'azkar_evening'.tr(), '7', FlutterIslamicIcons.solidCrescentMoon),
      AzkarTabCategoryItem('after_prayer', 'azkar_after_prayer'.tr(), '5', FlutterIslamicIcons.solidPrayer),
      AzkarTabCategoryItem('sleep', 'azkar_sleep'.tr(), '4', FlutterIslamicIcons.crescentMoon),
      AzkarTabCategoryItem('waking_up', 'azkar_waking_up'.tr(), '3', Icons.wb_twilight_rounded),
      AzkarTabCategoryItem('quranic_duas', 'azkar_quranic_duas'.tr(), '4', FlutterIslamicIcons.quran2),
      AzkarTabCategoryItem('tasbeeh', 'smart_tasbeeh'.tr(), null, FlutterIslamicIcons.solidTasbih),
    ];

    final body = AdaptiveLayoutBuilder.tiered(
      mobile: AdaptiveTierSlot.all(
        (_, _, spec) => AzkarMobileTabLayout(categories: categories, spec: spec),
      ),
      tablet: AdaptiveTierSlot.all(
        (_, _, spec) => AzkarTabletTabLayout(categories: categories, spec: spec),
      ),
      desktop: AdaptiveTierSlot.all(
        (_, _, spec) => AzkarDesktopTabLayout(categories: categories, spec: spec),
      ),
    );

    if (sl.isRegistered<TimedAzkarCubit>()) {
      return BlocProvider.value(
        value: sl<TimedAzkarCubit>()..ensureLoaded(),
        child: body,
      );
    }

    return BlocProvider(
      create: (_) =>
          TimedAzkarCubit(AzkarLocalDataSourceImpl())..loadForCurrentTime(),
      child: body,
    );
  }
}

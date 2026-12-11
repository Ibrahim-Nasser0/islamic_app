import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection_container.dart' as di;
import '../../../core/responsive/responsive.dart';
import '../../../core/services/windows/windows_desktop_cubit.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../notifications/presentation/cubit/permission_readiness_cubit.dart';
import '../../quran/presentation/cubit/daily_wird_cubit.dart';
import '../presentation/cubit/settings_cubit.dart';
import '../presentation/cubit/settings_state.dart';
import '../presentation/views/widgets/desktop/settings_desktop_layout.dart';
import '../presentation/views/widgets/mobile/settings_mobile_layout.dart';
import '../presentation/views/widgets/tablet/settings_tablet_layout.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsCubit _settingsCubit;
  late final PermissionReadinessCubit _permCubit;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _settingsCubit = di.sl<SettingsCubit>()..refreshReliability();
    _permCubit = di.sl<PermissionReadinessCubit>()..refresh();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _settingsCubit.refreshReliability();
        _permCubit.refresh();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _settingsCubit.close();
    _permCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _settingsCubit),
        BlocProvider.value(value: _permCubit),
        BlocProvider.value(value: di.sl<DailyWirdCubit>()..loadWird()),
        if (di.sl.isRegistered<WindowsDesktopCubit>())
          BlocProvider.value(value: di.sl<WindowsDesktopCubit>()),
      ],
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAr = context.locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'settings'.tr(),
        showBackButton: true,
        showSettingsButton: false,
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (p, c) => p != c,
        builder: (context, state) => AdaptiveLayoutBuilder.tiered(
          mobile: AdaptiveTierSlot.all(
            (_, _, spec) =>
                SettingsMobileLayout(state: state, isAr: isAr, spec: spec),
          ),
          tablet: AdaptiveTierSlot.all(
            (_, _, spec) =>
                SettingsTabletLayout(state: state, isAr: isAr, spec: spec),
          ),
          desktop: AdaptiveTierSlot.all(
            (_, _, spec) =>
                SettingsDesktopLayout(state: state, isAr: isAr, spec: spec),
          ),
        ),
      ),
    );
  }
}

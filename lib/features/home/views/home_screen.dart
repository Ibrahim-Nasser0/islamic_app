import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/window_size_class.dart';
import '../../../core/services/windows/windows_desktop_cubit.dart';
import '../../../core/widgets/navbar/adaptive_nav_scaffold.dart';
import '../../settings/domain/entities/windows_desktop_prefs.dart';
import '../presentation/cubit/prayer_times_cubit.dart';
import 'widgets/ahadith_tab_view.dart';
import 'widgets/azkar_tab_view.dart';
import 'widgets/home_prayer_view.dart';
import 'widgets/quran_tab_view.dart';
import 'widgets/worship_tab_view.dart';

/// Main Application Shell Screen delegating 3-tier navigation to [AdaptiveNavScaffold].
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final List<Widget> _primaryTabs;

  @override
  void initState() {
    super.initState();
    _primaryTabs = [
      HomePrayerView(
        onOpenAzkarTab: () => _selectTab(2),
        onOpenWorshipTab: () => _selectTab(4),
      ),
      const QuranTabView(),
      const AzkarTabView(),
      const AhadithTabView(),
    ];
  }

  void _selectTab(int index) {
    if (_currentIndex != index && mounted) {
      setState(() => _currentIndex = index);
    }
  }

  AdaptiveNavMode? _mapOverride(WindowsNavStyle style) => switch (style) {
        WindowsNavStyle.auto => null,
        WindowsNavStyle.topBar => AdaptiveNavMode.topBar,
        WindowsNavStyle.sideRail => AdaptiveNavMode.sideRail,
      };

  @override
  Widget build(BuildContext context) {
    final items = [
      NavItem(
        icon: FlutterIslamicIcons.mosque,
        activeIcon: FlutterIslamicIcons.solidMosque,
        label: 'home'.tr(),
      ),
      NavItem(
        icon: FlutterIslamicIcons.quran2,
        activeIcon: FlutterIslamicIcons.solidQuran2,
        label: 'quran'.tr(),
      ),
      NavItem(
        icon: FlutterIslamicIcons.prayer,
        activeIcon: FlutterIslamicIcons.solidPrayer,
        label: 'azkar'.tr(),
      ),
      NavItem(
        icon: FlutterIslamicIcons.mohammad,
        activeIcon: FlutterIslamicIcons.solidMohammad,
        label: 'ahadeth'.tr(),
      ),
      NavItem(
        icon: FlutterIslamicIcons.solidSajadah,
        activeIcon: FlutterIslamicIcons.solidSajadah,
        label: 'nav_worship_stats'.tr(),
        showInBottomBar: false,
      ),
    ];

    final tabs = [
      ..._primaryTabs,
      WorshipTabView(isActive: _currentIndex == 4),
    ];

    final desktopCubit =
        Platform.isWindows && sl.isRegistered<WindowsDesktopCubit>()
            ? sl<WindowsDesktopCubit>()
            : null;

    Widget shell;
    if (desktopCubit != null) {
      shell = BlocBuilder<WindowsDesktopCubit, WindowsDesktopPrefs>(
        bloc: desktopCubit,
        buildWhen: (p, c) => p.navStyle != c.navStyle,
        builder: (_, prefs) => AdaptiveNavScaffold(
          currentIndex: _currentIndex,
          onTap: _selectTab,
          items: items,
          tabs: tabs,
          desktopNavOverride: _mapOverride(prefs.navStyle),
        ),
      );
    } else {
      shell = AdaptiveNavScaffold(
        currentIndex: _currentIndex,
        onTap: _selectTab,
        items: items,
        tabs: tabs,
      );
    }

    if (sl.isRegistered<PrayerTimesCubit>()) {
      return BlocProvider(
        create: (_) => sl<PrayerTimesCubit>()..loadPrayerTimes(),
        child: shell,
      );
    }
    return shell;
  }
}

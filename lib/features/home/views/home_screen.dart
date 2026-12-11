import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/services/windows/windows_desktop_cubit.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/navbar/morphing_nav_bar.dart';
import '../../../core/widgets/navbar/sanctuary_nav_rail.dart';
import '../../../core/widgets/navbar/sanctuary_top_nav_bar.dart';
import '../../settings/domain/entities/windows_desktop_prefs.dart';
import 'widgets/ahadith_tab_view.dart';
import 'widgets/azkar_tab_view.dart';
import 'widgets/home_prayer_view.dart';
import 'widgets/quran_tab_view.dart';

/// Main Application Shell Screen with Custom AppBar and adaptive Navigation.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      HomePrayerView(onOpenAzkarTab: () => _selectTab(2)),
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
    ];

    final desktopCubit = Platform.isWindows && sl.isRegistered<WindowsDesktopCubit>()
        ? sl<WindowsDesktopCubit>()
        : null;

    if (desktopCubit != null) {
      return BlocBuilder<WindowsDesktopCubit, WindowsDesktopPrefs>(
        bloc: desktopCubit,
        buildWhen: (p, c) => p.navStyle != c.navStyle,
        builder: (context, prefs) => _buildAdaptiveShell(
          items: items,
          useTopBar: prefs.navStyle == WindowsNavStyle.topBar,
        ),
      );
    }
    return _buildAdaptiveShell(items: items, useTopBar: false);
  }

  Widget _buildAdaptiveShell({
    required List<NavItem> items,
    required bool useTopBar,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (useTopBar && constraints.maxWidth >= 600) {
          return Scaffold(
            appBar: SanctuaryTopNavBar(
              currentIndex: _currentIndex,
              items: items,
              onTap: _selectTab,
            ),
            body: IndexedStack(index: _currentIndex, children: _tabs),
          );
        }

        final useRail = constraints.maxWidth >= 600;
        final isExpanded = constraints.maxWidth >= 960;

        return Scaffold(
          extendBody: !useRail,
          appBar: const CustomAppBar(),
          body: useRail
              ? Row(
                  children: [
                    SanctuaryNavRail(
                      currentIndex: _currentIndex,
                      items: items,
                      extended: isExpanded,
                      onTap: _selectTab,
                    ),
                    Expanded(
                      child: IndexedStack(index: _currentIndex, children: _tabs),
                    ),
                  ],
                )
              : IndexedStack(index: _currentIndex, children: _tabs),
          bottomNavigationBar: useRail
              ? null
              : MorphingNavBar(
                  currentIndex: _currentIndex,
                  onTap: _selectTab,
                  items: items,
                ),
        );
      },
    );
  }
}

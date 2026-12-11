import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../presentation/cubit/duas_cubit.dart';
import 'widgets/desktop/duas_desktop_layout.dart';
import 'widgets/mobile/duas_mobile_layout.dart';
import 'widgets/tablet/duas_tablet_layout.dart';

/// Full-screen offline library of Duas delegating layout to Mobile / Tablet / Desktop shells.
class DuasScreen extends StatelessWidget {
  final String? initialCategoryId;

  const DuasScreen({super.key, this.initialCategoryId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DuasCubit>()..loadDuas(initialCategoryId: initialCategoryId),
      child: const _DuasView(),
    );
  }
}

class _DuasView extends StatefulWidget {
  const _DuasView();

  @override
  State<_DuasView> createState() => _DuasViewState();
}

class _DuasViewState extends State<_DuasView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'duas_library_title'.tr(),
        showBackButton: true,
        showSettingsButton: false,
      ),
      body: AdaptiveLayoutBuilder.tiered(
        mobile: AdaptiveTierSlot.all(
          (_, _, spec) => DuasMobileLayout(
            searchController: _searchCtrl,
            spec: spec,
          ),
        ),
        tablet: AdaptiveTierSlot.all(
          (_, _, spec) => DuasTabletLayout(
            searchController: _searchCtrl,
            spec: spec,
          ),
        ),
        desktop: AdaptiveTierSlot.all(
          (_, _, spec) => DuasDesktopLayout(
            searchController: _searchCtrl,
            spec: spec,
          ),
        ),
      ),
    );
  }
}

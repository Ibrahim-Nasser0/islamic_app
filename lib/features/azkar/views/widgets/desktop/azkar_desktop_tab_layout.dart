import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/routes/routes.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../../home/views/widgets/azkar_tab_category_tile.dart';
import '../../../data/datasources/azkar_local_data_source.dart';
import '../../../data/repositories/azkar_repository_impl.dart';
import '../../../presentation/cubit/azkar_cubit.dart';
import '../../../presentation/cubit/timed_azkar_cubit.dart';
import '../azkar_category_scroll_body.dart';
import '../azkar_duas_entry_card.dart';

/// Desktop (>= 1024 dp) Master-Detail Azkar Workspace:
/// Start sidebar selects categories live; End pane renders interactive Dhikr cards directly.
class AzkarDesktopTabLayout extends StatefulWidget {
  final List<AzkarTabCategoryItem> categories;
  final ResponsiveSpec spec;

  const AzkarDesktopTabLayout({
    super.key,
    required this.categories,
    required this.spec,
  });

  @override
  State<AzkarDesktopTabLayout> createState() => _AzkarDesktopTabLayoutState();
}

class _AzkarDesktopTabLayoutState extends State<AzkarDesktopTabLayout> {
  late final AzkarCubit _azkarCubit;
  String _selectedId = 'morning';

  @override
  void initState() {
    super.initState();
    _selectedId = context.read<TimedAzkarCubit>().state.recommendedPeriod.categoryId;
    if (_selectedId == 'tasbeeh') _selectedId = 'morning';
    _azkarCubit = sl.isRegistered<AzkarCubit>()
        ? sl<AzkarCubit>()
        : AzkarCubit(
            repository: AzkarRepositoryImpl(
              localDataSource: AzkarLocalDataSourceImpl(),
            ),
          );
    _azkarCubit.selectCategory(_selectedId);
  }

  @override
  void dispose() {
    _azkarCubit.close();
    super.dispose();
  }

  void _onCategoryTap(AzkarTabCategoryItem item) {
    AppHaptics.selection();
    if (item.id == 'tasbeeh') {
      Navigator.pushNamed(context, Routes.tasbeeh);
      return;
    }
    if (_selectedId == item.id) return;
    setState(() => _selectedId = item.id);
    _azkarCubit.selectCategory(item.id);
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final theme = Theme.of(context);
    final recId = context.select<TimedAzkarCubit, String>(
      (c) => c.state.recommendedPeriod.categoryId,
    );
    final sidebarWidth = widget.spec.sidePanelWidth;

    return BlocProvider.value(
      value: _azkarCubit,
      child: Row(
        children: [
          Container(
            width: sidebarWidth,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: BorderDirectional(
                end: BorderSide(color: appColors.cardBorder, width: 0.9),
              ),
            ),
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                const AzkarDuasEntryCard(),
                const Gap(14),
                for (final cat in widget.categories) ...[
                  _DesktopCategoryItem(
                    item: cat,
                    selected: cat.id == _selectedId,
                    recommended: cat.id == recId,
                    onTap: () => _onCategoryTap(cat),
                  ),
                  const Gap(6),
                ],
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: AzkarCategoryScrollBody(
                  horizontalPadding: widget.spec.horizontalGutter,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopCategoryItem extends StatelessWidget {
  final AzkarTabCategoryItem item;
  final bool selected;
  final bool recommended;
  final VoidCallback onTap;

  const _DesktopCategoryItem({
    required this.item,
    required this.selected,
    required this.recommended,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Material(
      color: selected ? appColors.navActivePillBg : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected
              ? appColors.accentGold.withValues(alpha: 0.48)
              : appColors.cardBorder.withValues(alpha: 0.55),
          width: 0.9,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 19,
                color: selected || recommended
                    ? appColors.accentGold
                    : appColors.textMuted,
              ),
              const Gap(10),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected ? appColors.accentGold : appColors.textPrimary,
                  ),
                ),
              ),
              if (item.count != null)
                Text(
                  item.count!,
                  style: TextStyle(fontSize: 11.5, color: appColors.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

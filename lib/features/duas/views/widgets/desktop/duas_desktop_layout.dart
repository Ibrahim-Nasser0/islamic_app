import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/responsive/responsive_spec.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/utils/haptics.dart';
import '../../../domain/entities/dua_item.dart';
import '../../../presentation/cubit/duas_cubit.dart';
import '../../../presentation/cubit/duas_state.dart';
import '../duas_shared_feed.dart';

/// Desktop (>= 1024 dp) Master-Detail Duas Workspace:
/// Start sidebar holds search, All/Favorites tabs & vertical categories; End pane renders a 2-col Dua grid.
class DuasDesktopLayout extends StatelessWidget {
  final TextEditingController searchController;
  final ResponsiveSpec spec;

  const DuasDesktopLayout({
    super.key,
    required this.searchController,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final theme = Theme.of(context);
    final cubit = context.read<DuasCubit>();
    final sidebarWidth = spec.tierValue<double>(sm: 290, md: 320, lg: 340);

    return Row(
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
              DuasSearchAndTabs(
                searchController: searchController,
                verticalGapLarge: true,
              ),
              const Gap(16),
              BlocSelector<DuasCubit, DuasState, String>(
                selector: (s) => s.selectedCategoryId,
                builder: (_, selectedCategoryId) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final cat in DuaCategoryType.values) ...[
                      _DesktopDuaCategoryTile(
                        label: cat.labelKey.tr(),
                        selected: selectedCategoryId == cat.id,
                        onTap: () {
                          AppHaptics.selection();
                          cubit.selectCategory(cat.id);
                        },
                      ),
                      const Gap(6),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: DuasCardsFeed(
                columns: 2,
                horizontalPadding: spec.horizontalGutter,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DesktopDuaCategoryTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DesktopDuaCategoryTile({
    required this.label,
    required this.selected,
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Icon(
                selected ? Icons.auto_awesome_rounded : Icons.menu_book_outlined,
                size: 17,
                color: selected ? appColors.accentGold : appColors.textMuted,
              ),
              const Gap(10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected ? appColors.accentGold : appColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

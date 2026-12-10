import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/widgets/animations/button_animation.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../domain/entities/mosque.dart';
import 'mosque_list_card.dart';

/// Sanctuary Mosque List View with instant local search, pull-to-refresh, & empty states.
class MosquesListView extends StatefulWidget {
  final List<Mosque> allMosques;
  final List<Mosque> filteredMosques;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Mosque> onMosqueSelected;
  final ValueChanged<Mosque> onDirections;
  final Future<void> Function() onRefresh;
  final VoidCallback onExpandRadius;

  const MosquesListView({
    super.key,
    required this.allMosques,
    required this.filteredMosques,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onMosqueSelected,
    required this.onDirections,
    required this.onRefresh,
    required this.onExpandRadius,
  });

  @override
  State<MosquesListView> createState() => _MosquesListViewState();
}

class _MosquesListViewState extends State<MosquesListView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant MosquesListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _searchController.text) {
      _searchController.text = widget.searchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.allMosques.isEmpty) {
      return _EmptyMosquesState(
        title: 'no_mosques_found'.tr(),
        subtitle: 'no_mosques_found_desc'.tr(),
        actionText: 'radius_5km'.tr(),
        onAction: widget.onExpandRadius,
      );
    }

    final nearestId = widget.allMosques.first.id;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 6.h),
          child: CustomTextField(
            controller: _searchController,
            hint: 'mosque_search_hint'.tr(),
            prefixIcon: Icon(Icons.search_rounded, size: 19.sp),
            suffixIcon: widget.searchQuery.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.close_rounded, size: 18.sp),
                    onPressed: () {
                      _searchController.clear();
                      widget.onSearchChanged('');
                    },
                  )
                : null,
            onChanged: widget.onSearchChanged,
          ),
        ),
        Expanded(
          child: widget.filteredMosques.isEmpty
              ? _EmptyMosquesState(
                  title: 'mosque_search_empty'.tr(),
                  subtitle: 'mosque_search_hint'.tr(),
                )
              : AppRefreshIndicator(
                  onRefresh: widget.onRefresh,
                  child: ListView.builder(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.only(top: 2.h, bottom: 20.h),
                    itemCount: widget.filteredMosques.length,
                    itemBuilder: (context, index) {
                      final mosque = widget.filteredMosques[index];
                      return MosqueListCard(
                        key: ValueKey<String>(mosque.id),
                        mosque: mosque,
                        isNearest: mosque.id == nearestId,
                        onTap: () => widget.onMosqueSelected(mosque),
                        onDirections: () => widget.onDirections(mosque),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _EmptyMosquesState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? actionText;
  final VoidCallback? onAction;

  const _EmptyMosquesState({
    required this.title,
    required this.subtitle,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OctagonalIconFrame(
              size: 62,
              active: true,
              child: Icon(
                FlutterIslamicIcons.locationMosque,
                size: 26.sp,
                color: appColors.accentGold,
              ),
            ),
            Gap(16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 15.5.sp.clamp(14.0, 19.0),
              ),
            ),
            Gap(6.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: appColors.textMuted,
                fontSize: 12.5.sp.clamp(11.5, 15.0),
              ),
            ),
            if (actionText != null && onAction != null) ...[
              Gap(18.h),
              CustomButton(
                text: actionText!,
                width: 150.w,
                height: 44.h,
                borderRadius: 12,
                fontSize: 13.sp,
                onPressed: onAction,
              ).buttonAnimation(),
            ],
          ],
        ),
      ),
    );
  }
}

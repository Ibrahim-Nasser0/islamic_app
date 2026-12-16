import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../domain/entities/mosque.dart';
import 'mosque_list_card.dart';
import 'mosques_status_views.dart';

/// Sanctuary Mosque List View with instant local search, adaptive grid support, & empty states.
class MosquesListView extends StatefulWidget {
  final List<Mosque> allMosques;
  final List<Mosque> filteredMosques;
  final String searchQuery;
  final int columns;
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
    this.columns = 1,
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
      return MosquesEmptyState(
        title: 'no_mosques_found'.tr(),
        subtitle: 'no_mosques_found_desc'.tr(),
        actionText: 'radius_5km'.tr(),
        onAction: widget.onExpandRadius,
      );
    }

    final nearestId = widget.allMosques.first.id;
    final horizontalPad = context.responsive.horizontalGutter.clamp(12.0, 20.0);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(horizontalPad, 4.h, horizontalPad, 6.h),
          child: CustomTextField(
            controller: _searchController,
            hint: 'mosque_search_hint'.tr(),
            prefixIcon: Icon(Icons.search_rounded, size: 19.sp.clamp(17.0, 22.0)),
            suffixIcon: widget.searchQuery.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.close_rounded, size: 18.sp.clamp(16.0, 21.0)),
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
              ? MosquesEmptyState(
                  title: 'mosque_search_empty'.tr(),
                  subtitle: 'mosque_search_hint'.tr(),
                )
              : AppRefreshIndicator(
                  onRefresh: widget.onRefresh,
                  child: widget.columns <= 1
                      ? ListView.builder(
                          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.only(top: 2.h, bottom: 20.h),
                          itemCount: widget.filteredMosques.length,
                          itemBuilder: (context, index) {
                            final mosque = widget.filteredMosques[index];
                            return MosqueListCard(
                              key: ValueKey<String>(mosque.id),
                              mosque: mosque,
                              isNearest: mosque.id == nearestId,
                              margin: EdgeInsets.symmetric(
                                horizontal: horizontalPad,
                                vertical: 5.5.h,
                              ),
                              onTap: () => widget.onMosqueSelected(mosque),
                              onDirections: () => widget.onDirections(mosque),
                            );
                          },
                        )
                      : SingleChildScrollView(
                          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(horizontalPad, 6.h, horizontalPad, 20.h),
                          child: ResponsiveCardGrid(
                            columns: widget.columns,
                            horizontalSpacing: 12,
                            verticalSpacing: 10,
                            children: [
                              for (final mosque in widget.filteredMosques)
                                MosqueListCard(
                                  key: ValueKey<String>(mosque.id),
                                  mosque: mosque,
                                  isNearest: mosque.id == nearestId,
                                  margin: EdgeInsets.zero,
                                  onTap: () => widget.onMosqueSelected(mosque),
                                  onDirections: () => widget.onDirections(mosque),
                                ),
                            ],
                          ),
                        ),
                ),
        ),
      ],
    );
  }
}

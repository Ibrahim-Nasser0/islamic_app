import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/widgets/custom_skeleton.dart';
import '../../../domain/entities/hadith_item.dart';
import '../../../presentation/cubit/hadith_state.dart';
import '../hadith_card_item.dart';
import '../hadith_detail_content.dart';

/// Desktop (>= 1024 dp) Master-Detail Hadith Reader inside [HadithListScreen].
class HadithListDesktopLayout extends StatefulWidget {
  final HadithState state;
  final ScrollController scrollController;
  final ResponsiveSpec spec;

  const HadithListDesktopLayout({
    super.key,
    required this.state,
    required this.scrollController,
    required this.spec,
  });

  @override
  State<HadithListDesktopLayout> createState() => _HadithListDesktopLayoutState();
}

class _HadithListDesktopLayoutState extends State<HadithListDesktopLayout> {
  HadithItem? _selected;

  HadithItem? get _effectiveSelected {
    final list = widget.state.hadiths;
    if (list.isEmpty) return null;
    if (_selected != null && list.any((h) => h.number == _selected!.number)) {
      return _selected;
    }
    return list.first;
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final list = widget.state.hadiths;
    final selected = _effectiveSelected;
    final listWidth = widget.spec.tierValue<double>(sm: 380, md: 420, lg: 460, xl: 500);

    return Row(
      children: [
        Container(
          width: listWidth,
          decoration: BoxDecoration(
            border: BorderDirectional(
              end: BorderSide(color: appColors.cardBorder, width: 0.9),
            ),
          ),
          child: ListView.separated(
            controller: widget.scrollController,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            itemCount: list.length + (widget.state.isLoadingMore ? 1 : 0),
            separatorBuilder: (_, _) => Gap(12.h),
            itemBuilder: (_, index) {
              if (index >= list.length) {
                return CustomSkeleton(height: 84.h, borderRadius: 16.r);
              }
              final item = list[index];
              final isSelected = selected?.number == item.number;
              return DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(
                    color: isSelected
                        ? appColors.accentGold.withValues(alpha: 0.7)
                        : Colors.transparent,
                    width: 1.4,
                  ),
                ),
                child: HadithCardItem(
                  hadith: item,
                  onTap: () => setState(() => _selected = item),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: selected == null
              ? const SizedBox.shrink()
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.spec.horizontalGutter,
                    vertical: 16,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: HadithDetailContent(
                        hadith: selected,
                        showInlineCopyButton: true,
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

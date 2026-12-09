import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/utils/extensions.dart';
import 'package:islamic_app/core/utils/haptics.dart';
import 'package:islamic_app/core/widgets/animations/button_animation.dart';

import 'segmented_circular_progress_painter.dart';

class OnboardingNavBar extends StatelessWidget {
  final PageController pageController;
  final int totalPages;
  final int currentPage;
  final VoidCallback onComplete;

  const OnboardingNavBar({
    super.key,
    required this.pageController,
    required this.totalPages,
    required this.currentPage,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isLastPage = currentPage == totalPages - 1;
    final IconData centerIcon =
        isLastPage ? Icons.check_rounded : Icons.arrow_forward_rounded;
    final semanticsLabel = isLastPage
        ? 'get_started'.tr()
        : 'onboarding_next_semantics'.tr(
            namedArgs: {'current': '${currentPage + 1}', 'total': '$totalPages'},
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: semanticsLabel,
          child: GestureDetector(
            onTap: () {
              AppHaptics.medium();
              if (!isLastPage) {
                pageController.nextPage(
                  duration: reduceMotion
                      ? const Duration(milliseconds: 1)
                      : const Duration(milliseconds: 400),
                  curve: Curves.easeInOutCubic,
                );
              } else {
                onComplete();
              }
            },
            child: SizedBox(
              width: 74.w,
              height: 74.w,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      size: Size(74.w, 74.w),
                      painter: SegmentedCircularProgressPainter(
                        totalSegments: totalPages,
                        activeSegments: currentPage + 1,
                        activeColor: appColors.accentGold,
                        inactiveColor:
                            theme.colorScheme.primary.withValues(alpha: 0.18),
                        strokeWidth: 3.5.w,
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                  width: 56.w,
                  height: 56.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primaryContainer,
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: appColors.accentGold.withValues(alpha: 0.45),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    transitionBuilder: (child, anim) => ScaleTransition(
                      scale: anim,
                      child: child,
                    ),
                    child: Icon(
                      centerIcon,
                      key: ValueKey<IconData>(centerIcon),
                      color: isLastPage ? appColors.accentGold : Colors.white,
                      size: 24.sp,
                    ),
                  ),
                ).buttonAnimation(),
              ],
            ),
          ),
        ),
        ),
        Gap(10.h),
        AnimatedSwitcher(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 250),
          child: Text(
            isLastPage ? 'get_started'.tr() : '${currentPage + 1} / $totalPages',
            key: ValueKey<bool>(isLastPage),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: isLastPage ? FontWeight.bold : FontWeight.w600,
              color: isLastPage ? appColors.accentGold : appColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

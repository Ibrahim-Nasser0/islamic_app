import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/utils/constants.dart';
import 'package:islamic_app/core/utils/extensions.dart';
import 'package:islamic_app/core/utils/haptics.dart';
import 'package:islamic_app/features/notifications/presentation/cubit/permission_readiness_cubit.dart';

import '../../cubit/onboarding_cubit.dart';
import '../../models/page_view_item_model.dart';
import 'onboarding_nav_bar.dart';
import 'page_view_item.dart';

class OnBoardingPageView extends StatefulWidget {
  const OnBoardingPageView({super.key});

  @override
  State<OnBoardingPageView> createState() => _OnBoardingPageViewState();
}

class _OnBoardingPageViewState extends State<OnBoardingPageView> {
  late final PageController _pageController;
  late final PermissionReadinessCubit _permCubit;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _permCubit = di.sl<PermissionReadinessCubit>()..refresh();
    _lifecycle = AppLifecycleListener(onResume: () => _permCubit.refresh());
    _pageController = PageController();
    _pageController.addListener(() {
      final page = _pageController.page?.round() ?? 0;
      if (mounted) context.read<OnboardingCubit>().setPage(page);
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _permCubit.close();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<PageViewItemModel> pages = AppConstants.onBoardingPages(context);
    final appColors = context.appColors;
    final onboardingCubit = context.read<OnboardingCubit>();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return BlocProvider.value(
      value: _permCubit,
      child: SafeArea(
        child: BlocSelector<OnboardingCubit, OnboardingState, int>(
          selector: (s) => s.currentPage,
          builder: (_, currentPage) {
            final isLastPage = currentPage == pages.length - 1;
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  child: Container(
                    constraints: BoxConstraints(minHeight: 48.h),
                    alignment: AlignmentDirectional.centerEnd,
                    child: AnimatedOpacity(
                      opacity: isLastPage ? 0.0 : 1.0,
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 250),
                      child: IgnorePointer(
                        ignoring: isLastPage,
                        child: TextButton(
                          onPressed: () {
                            AppHaptics.light();
                            onboardingCubit.completeOnboarding();
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                            backgroundColor: appColors.badgeBackground,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.r),
                              side: BorderSide(
                                color: appColors.accentGold.withValues(alpha: 0.35),
                                width: 0.8,
                              ),
                            ),
                          ),
                          child: Text(
                            'skip'.tr(),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                              color: appColors.accentGold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pages.length,
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) =>
                        PageViewItem(pageViewItemModel: pages[index]),
                  ),
                ),
                Gap(12.h),
                OnboardingNavBar(
                  pageController: _pageController,
                  totalPages: pages.length,
                  currentPage: currentPage,
                  onComplete: onboardingCubit.completeOnboarding,
                ),
                Gap(24.h),
              ],
            );
          },
        ),
      ),
    );
  }
}

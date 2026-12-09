import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/animations/button_animation.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../presentation/cubit/qibla_cubit.dart';
import '../../presentation/cubit/qibla_state.dart';

/// Localized city pill header rebuilding only when location metadata updates.
class QiblaLocationBadge extends StatelessWidget {
  const QiblaLocationBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final lang = context.locale.languageCode;

    return BlocBuilder<QiblaCubit, QiblaState>(
      buildWhen: (prev, curr) =>
          curr is QiblaLoaded &&
          (prev is! QiblaLoaded ||
              prev.data.locationName != curr.data.locationName ||
              prev.data.locationNameEn != curr.data.locationNameEn),
      builder: (context, state) {
        if (state is! QiblaLoaded) return const SizedBox.shrink();
        final city = state.data.localizedLocation(lang);
        final display = city.isNotEmpty ? city : 'cairo_egypt'.tr();

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: appColors.badgeBackground,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: appColors.accentGold.withValues(alpha: 0.3),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 14.sp,
                color: appColors.accentGold,
              ),
              Gap(6.w),
              Flexible(
                child: Text(
                  display,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Error state view with localized retry action for Qibla compass initialization.
class QiblaErrorView extends StatelessWidget {
  final String messageKey;

  const QiblaErrorView({super.key, required this.messageKey});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.explore_off_rounded,
              size: 44.sp,
              color: theme.colorScheme.error,
            ),
            Gap(12.h),
            Text(
              messageKey.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Gap(18.h),
            CustomButton(
              text: 'retry'.tr(),
              icon: Icons.refresh_rounded,
              width: 180.w,
              height: 46.h,
              onPressed: () => context.read<QiblaCubit>().initQibla(),
            ).buttonAnimation(),
          ],
        ),
      ),
    );
  }
}

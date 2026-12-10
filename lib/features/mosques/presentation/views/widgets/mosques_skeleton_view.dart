import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/extensions.dart';
import '../../../../../core/widgets/custom_skeleton.dart';

/// Sanctuary shimmer placeholder while nearby mosques load.
class MosquesSkeletonView extends StatelessWidget {
  const MosquesSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.only(bottom: 11.h),
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: appColors.cardBorder, width: 0.85),
          ),
          child: Row(
            children: [
              CustomSkeleton(width: 40.r, height: 40.r, borderRadius: 12),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomSkeleton(width: 150.w, height: 15.h, borderRadius: 4),
                    Gap(6.h),
                    CustomSkeleton(width: 105.w, height: 11.h, borderRadius: 4),
                    Gap(8.h),
                    Row(
                      children: [
                        CustomSkeleton(width: 56.w, height: 18.h, borderRadius: 7),
                        Gap(8.w),
                        CustomSkeleton(width: 82.w, height: 18.h, borderRadius: 7),
                      ],
                    ),
                  ],
                ),
              ),
              Gap(8.w),
              CustomSkeleton(width: 44.r, height: 44.r, borderRadius: 13),
            ],
          ),
        );
      },
    );
  }
}

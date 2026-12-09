import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/utils/haptics.dart';

import '../../models/adhan_atmosphere.dart';

/// Card displaying the authentic prophetic post-Adhan supplication in Arabic with accessible copy action.
class AdhanPostDuaaCard extends StatelessWidget {
  const AdhanPostDuaaCard({super.key});

  // Sacred prophetic text preserved in authentic Arabic regardless of UI locale.
  static const String _duaaArabicText =
      'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ، وَالصَّلَاةِ القَائِمَةِ، '
      'آتِ مُحَمَّدًا الوَسِيلَةَ وَالفَضِيلَةَ، '
      'وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 18.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: AdhanAtmosphere.goldMuted.withValues(alpha: 0.32),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 16.r,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTopBanner(context),
          Padding(
            padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 16.h),
            child: Column(
              children: [
                Text(
                  _duaaArabicText,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 16.5.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 2.0,
                    fontFamily: 'Amiri',
                  ),
                ),
                Gap(12.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    'adhan_post_duaa_ref'.tr(),
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AdhanAtmosphere.goldMuted.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBanner(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AdhanAtmosphere.goldMuted.withValues(alpha: 0.12),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(23.r),
          topRight: Radius.circular(23.r),
        ),
        border: Border(
          bottom: BorderSide(
            color: AdhanAtmosphere.goldMuted.withValues(alpha: 0.22),
            width: 0.8.w,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_stories_rounded,
                    size: 16.sp, color: AdhanAtmosphere.goldBright),
                Gap(8.w),
                Flexible(
                  child: Text(
                    'post_adhan_duaa'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Gap(8.w),
          _buildCopyButton(context),
        ],
      ),
    );
  }

  Widget _buildCopyButton(BuildContext context) {
    return Semantics(
      button: true,
      label: 'copy_duaa'.tr(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _copyDuaa(context),
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            constraints: BoxConstraints(minHeight: 36.h),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 0.8.w,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.copy_rounded,
                    size: 13.sp, color: Colors.white.withValues(alpha: 0.9)),
                Gap(4.w),
                Text(
                  'copy_duaa'.tr(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _copyDuaa(BuildContext context) {
    AppHaptics.light();
    Clipboard.setData(const ClipboardData(text: _duaaArabicText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AdhanAtmosphere.activeEmerald),
            Gap(8.w),
            Expanded(
              child: Text('duaa_copied'.tr(),
                  style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: AdhanAtmosphere.toastDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    );
  }
}

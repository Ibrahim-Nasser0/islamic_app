import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/responsive/responsive.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../domain/entities/hadith_item.dart';
import 'widgets/hadith_detail_content.dart';

/// Full-screen Hadith detail screen reusing the shared [HadithDetailContent].
class HadithDetailScreen extends StatelessWidget {
  final HadithItem hadith;

  const HadithDetailScreen({super.key, required this.hadith});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'hadith_number_title'.tr(namedArgs: {'number': '${hadith.number}'}),
        showBackButton: true,
        showSettingsButton: false,
        extraActions: [
          IconButton(
            icon: Icon(
              Icons.copy_rounded,
              color: appColors.accentGold,
              size: 20.sp,
            ),
            tooltip: 'copy_hadith_tooltip'.tr(),
            onPressed: () =>
                HadithDetailContent.copyHadithToClipboard(context, hadith),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.only(top: 8.h, bottom: 40.h),
        child: ResponsiveContentFrame(
          maxWidth: 800,
          child: HadithDetailContent(hadith: hadith),
        ),
      ),
    );
  }
}

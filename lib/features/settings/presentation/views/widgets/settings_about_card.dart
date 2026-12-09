import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/config/app_config.dart';
import 'package:islamic_app/core/routes/routes.dart';
import 'package:islamic_app/core/utils/extensions.dart';
import 'package:islamic_app/core/utils/haptics.dart';
import 'package:islamic_app/core/widgets/custom_bottom_sheet.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/audio_credits_sheet.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/settings_icon_badge.dart';

/// Unified App Info card consolidating Share, Privacy Policy, Audio Credits & Waqf note.
class SettingsAboutCard extends StatelessWidget {
  const SettingsAboutCard({super.key});

  Future<void> _shareApp(BuildContext context, ThemeData theme) async {
    AppHaptics.medium();
    final msg = 'share_message_content'.tr(namedArgs: {'url': AppConfig.webSite});
    await Clipboard.setData(ClipboardData(text: msg));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'share_copied_feedback'.tr(),
          style: TextStyle(fontSize: 13.sp, color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: theme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: appColors.cardBorder, width: 0.8),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              const SettingsIconBadge(icon: FlutterIslamicIcons.crescentMoon),
              Gap(14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('app_name'.tr(), style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                    Gap(2.h),
                    Text(
                      'app_version_label'.tr(namedArgs: {'version': AppConfig.appVersion}),
                      style: TextStyle(fontSize: 12.sp, color: appColors.accentGold, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gap(10.h),
          Divider(color: appColors.cardBorder, height: 1),
          Gap(4.h),
          _AboutActionRow(
            icon: FlutterIslamicIcons.solidPrayer,
            title: 'share_app_title'.tr(),
            subtitle: 'share_app_desc'.tr(),
            trailingIcon: Icons.share_rounded,
            onTap: () => _shareApp(context, theme),
          ),
          Divider(color: appColors.cardBorder, height: 1),
          _AboutActionRow(
            icon: Icons.privacy_tip_outlined,
            title: 'privacy_policy_title'.tr(),
            subtitle: 'privacy_policy_subtitle'.tr(),
            trailingIcon: Icons.arrow_forward_ios_rounded,
            onTap: () { AppHaptics.light(); Navigator.pushNamed(context, Routes.privacyPolicy); },
          ),
          Divider(color: appColors.cardBorder, height: 1),
          Gap(10.h),
          InkWell(
            onTap: () {
              AppHaptics.light();
              showCustomBottomSheet(context: context, child: const AudioCreditsSheet());
            },
            borderRadius: BorderRadius.circular(10.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.graphic_eq_rounded, size: 13.sp, color: appColors.accentGold),
                  Gap(6.w),
                  Flexible(
                    child: Text(
                      'audio_source_credit_label'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11.sp, color: appColors.textMuted, fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Gap(6.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite_rounded, size: 13.sp, color: appColors.accentGold),
              Gap(6.w),
              Flexible(
                child: Text(
                  'waqf_note'.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.sp, color: appColors.textMuted, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AboutActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final IconData trailingIcon;
  final VoidCallback onTap;

  const _AboutActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailingIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 2.w),
          child: Row(
            children: [
              SettingsIconBadge(icon: icon),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Gap(2.h),
                    Text(subtitle, style: TextStyle(fontSize: 11.5.sp, color: appColors.textMuted)),
                  ],
                ),
              ),
              Icon(trailingIcon, size: 15.sp, color: appColors.accentGold),
            ],
          ),
        ),
      ),
    );
  }
}

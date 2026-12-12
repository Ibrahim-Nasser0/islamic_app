import 'dart:io';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:window_manager/window_manager.dart';

import '../routes/app_router.dart';
import '../routes/routes.dart';
import '../theme/typography.dart';
import '../utils/extensions.dart';
import '../utils/haptics.dart';
import 'islamic/gold_hairline_divider.dart';
import 'islamic/octagonal_icon_frame.dart';
import 'navbar/desktop/desktop_window_controls.dart';

/// Celestial Sanctuary AppBar anchored by an octagonal crest, gold divider, & Windows chrome.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBackButton;
  final bool showSettingsButton;
  final List<Widget>? extraActions;
  final bool? showWindowsChrome;

  const CustomAppBar({
    super.key,
    this.title,
    this.showBackButton = false,
    this.showSettingsButton = true,
    this.extraActions,
    this.showWindowsChrome,
  });

  @override
  Size get preferredSize {
    final base = 64.h;
    return Size.fromHeight(base.clamp(56.0, 80.0));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final width = MediaQuery.sizeOf(context).width;
    final hasWinChrome = showWindowsChrome ?? (Platform.isWindows && width >= 600);

    final titleWidget = Text(
      title ?? 'app_name'.tr(),
      style: AppTypography.quranAyah.copyWith(
        fontSize: 20.sp.clamp(17.0, 22.0),
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
        height: 1.25,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          color: appColors.navCapsuleBg.withValues(alpha: 0.96),
          child: SafeArea(
            bottom: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w.clamp(14.0, 26.0)),
                    child: Row(
                      children: [
                        if (showBackButton)
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                            iconSize: 20.sp.clamp(17.0, 21.0),
                            color: theme.colorScheme.onSurface,
                            onPressed: () {
                              AppHaptics.light();
                              Navigator.pop(context);
                            },
                          )
                        else
                          OctagonalIconFrame(
                            size: 38,
                            active: true,
                            child: Icon(
                              FlutterIslamicIcons.solidMosque,
                              size: 18.sp.clamp(16.0, 20.0),
                              color: appColors.accentGold,
                            ),
                          ),
                        Gap(12.w.clamp(10.0, 16.0)),
                        Expanded(
                          child: hasWinChrome
                              ? DragToMoveArea(
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: titleWidget,
                                  ),
                                )
                              : titleWidget,
                        ),
                        ...?extraActions,
                        if (showSettingsButton)
                          IconButton(
                            icon: Icon(
                              Icons.settings_outlined,
                              color: appColors.accentGold,
                            ),
                            iconSize: 22.sp.clamp(19.0, 23.0),
                            tooltip: 'settings'.tr(),
                            onPressed: () {
                              AppHaptics.light();
                              AppRouter.navigateTo(context, Routes.settings);
                            },
                          ),
                        if (hasWinChrome) ...[
                          const Gap(8),
                          Container(
                            width: 1,
                            height: 22,
                            color: appColors.cardBorder,
                          ),
                          const Gap(6),
                          const DesktopWindowControls(),
                        ],
                      ],
                    ),
                  ),
                ),
                const GoldHairlineDivider(jewelSize: 11),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../utils/extensions.dart';

/// Restrained Sanctuary capsule badge indicating the first Desktop Beta channel.
class DesktopBetaBadge extends StatelessWidget {
  final bool showVersion;
  final bool compact;

  const DesktopBetaBadge({
    super.key,
    this.showVersion = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final badge = 'desktop_beta_badge'.tr();
    final label = showVersion ? '$badge · ${AppConfig.desktopVersion}' : badge;

    return Tooltip(
      message: 'desktop_beta_tooltip'.tr(),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8,
          vertical: compact ? 1.5 : 2.5,
        ),
        decoration: BoxDecoration(
          color: appColors.accentGold.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: appColors.accentGold.withValues(alpha: 0.45),
            width: 0.75,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: compact ? 9.2 : 10.2,
            fontWeight: FontWeight.w700,
            color: appColors.accentGold,
            height: 1.1,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

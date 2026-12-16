import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/config/app_config.dart';
import 'package:flutter/material.dart';

import '../../core/di/injection_container.dart' as di;
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/extensions.dart';
import '../../core/widgets/widgets.dart';
import 'splash_route_resolver.dart';

/// Royal Islamic Splash Screen aligned with Celestial Obsidian sanctuary.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    final resolver = di.sl<SplashRouteResolver>();
    final launchDest = await resolver.resolveImmediateRoute();
    if (launchDest != null && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, launchDest.baseRoute);
        if (launchDest.pushRoute != null) {
          Navigator.pushNamed(
            context,
            launchDest.pushRoute!,
            arguments: launchDest.pushArgs,
          );
        }
      });
      return;
    }

    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, resolver.resolveFallbackRoute());
    });
  }

  @override
  Widget build(BuildContext context) {
    final gold = context.appColors.accentGold;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF060E0B), Color(0xFF0D1D17), Color(0xFF07100D)],
          ),
        ),
        child: Stack(
          children: [
            ManuscriptCorners(
              color: AppColors.secondaryLight.withValues(alpha: 0.45),
            ),
            SafeArea(
              child: Column(
                children: [
                  Gap(16.h),
                  _buildBasmalaFrieze(gold, reduceMotion: reduceMotion),
                  const Spacer(flex: 3),
                  _buildBrandSection(gold, reduceMotion: reduceMotion),
                  const Spacer(flex: 4),
                  _buildDotsIndicator(gold, reduceMotion: reduceMotion),
                  Gap(18.h),
                  Text(
                    AppConfig.isDesktopPlatform()
                        ? "${'app_version'.tr(namedArgs: {'version': AppConfig.displayVersion()})} • ${'desktop_beta_badge'.tr()}"
                        : 'app_version'.tr(namedArgs: {'version': AppConfig.displayVersion()}),
                    style: TextStyle(fontSize: 12.sp, color: AppColors.textDarkPrimary.withValues(alpha: 0.45)),
                  ),
                  Gap(16.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandSection(Color gold, {required bool reduceMotion}) {
    final icon = OctagonalIconFrame(
      size: 120,
      active: true,
      child: Icon(Icons.mosque_rounded, size: 48.sp, color: gold),
    );
    final title = Text(
      'app_name'.tr(),
      textAlign: TextAlign.center,
      style: AppTypography.quranAyah.copyWith(
        fontSize: 34.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.textDarkPrimary,
        height: 1.3,
      ),
    );
    final verse = Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      child: Text(
        'splash_verse'.tr(),
        textAlign: TextAlign.center,
        style: AppTypography.quranAyah.copyWith(fontSize: 17.sp, color: gold, height: 1.8),
      ),
    );
    return Column(
      children: [
        reduceMotion
            ? icon
            : icon.animate().scale(begin: const Offset(0.78, 0.78), duration: 700.ms, curve: Curves.easeOutBack).fadeIn(duration: 600.ms),
        Gap(28.h),
        reduceMotion
            ? title
            : title.animate().fade(duration: 600.ms, delay: 200.ms).slideY(begin: 0.2),
        Gap(10.h),
        reduceMotion
            ? verse
            : verse.animate().fade(duration: 600.ms, delay: 350.ms).slideY(begin: 0.2),
      ],
    );
  }

  Widget _buildBasmalaFrieze(Color gold, {required bool reduceMotion}) {
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ExcludeSemantics(child: RubElHizbMark(size: 11.w, color: gold.withValues(alpha: 0.7))),
        Gap(8.w),
        Text(
          'basmala_short'.tr(),
          style: AppTypography.quranAyah.copyWith(
            fontSize: 13.sp,
            color: gold.withValues(alpha: 0.85),
            height: 1.3,
          ),
        ),
        Gap(8.w),
        ExcludeSemantics(child: RubElHizbMark(size: 11.w, color: gold.withValues(alpha: 0.7))),
      ],
    );
    return reduceMotion ? row : row.animate().fadeIn(duration: 500.ms);
  }

  Widget _buildDotsIndicator(Color gold, {required bool reduceMotion}) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final dot = Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              width: 7.w,
              height: 7.w,
              decoration: BoxDecoration(shape: BoxShape.circle, color: gold.withValues(alpha: 0.7)),
            );
            return reduceMotion
                ? dot
                : dot.animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                      delay: Duration(milliseconds: index * 180),
                      duration: 600.ms,
                      begin: const Offset(0.6, 0.6),
                      end: const Offset(1.2, 1.2),
                    );
          }),
        ),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection_container.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../presentation/cubit/azkar_cubit.dart';
import '../presentation/cubit/azkar_state.dart';
import 'widgets/azkar_category_scroll_body.dart';

/// Category Azkar screen reusing the shared [AzkarCategoryScrollBody] inside [ResponsiveContentFrame].
class AzkarCategoryScreen extends StatelessWidget {
  final String categoryId;

  const AzkarCategoryScreen({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AzkarCubit>()..selectCategory(categoryId),
      child: const _AzkarCategoryView(),
    );
  }
}

class _AzkarCategoryView extends StatelessWidget {
  const _AzkarCategoryView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AzkarCubit, AzkarState>(
      buildWhen: (prev, curr) => prev.activeCategory?.id != curr.activeCategory?.id,
      builder: (context, state) {
        final category = state.activeCategory;
        final title = category != null ? category.titleKey.tr() : 'azkar'.tr();

        return Scaffold(
          appBar: CustomAppBar(
            title: title,
            showBackButton: true,
            showSettingsButton: false,
          ),
          body: AdaptiveLayoutBuilder.spec(
            builder: (_, _, spec) => Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: spec.isMobile ? double.infinity : 820,
                ),
                child: AzkarCategoryScrollBody(
                  horizontalPadding: spec.horizontalGutter,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

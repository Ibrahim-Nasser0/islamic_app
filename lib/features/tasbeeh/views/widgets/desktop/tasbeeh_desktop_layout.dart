import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../presentation/cubit/tasbeeh_cubit.dart';
import '../../../presentation/cubit/tasbeeh_state.dart';
import '../tasbeeh_stage_body.dart';

/// Desktop (>= 1024 dp) split Tasbeeh workspace with Spacebar shortcut support.
class TasbeehDesktopLayout extends StatelessWidget {
  final ResponsiveSpec spec;
  final VoidCallback onCustomizeWird;

  const TasbeehDesktopLayout({
    super.key,
    required this.spec,
    required this.onCustomizeWird,
  });

  void _incrementActiveMode(BuildContext context) {
    final cubit = context.read<TasbeehCubit>();
    if (cubit.state.mode == TasbeehMode.wird) {
      cubit.incrementWird();
    } else {
      cubit.increment();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space): () =>
            _incrementActiveMode(context),
      },
      child: Focus(
        autofocus: true,
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: ResponsiveContentFrame(
              child: TasbeehStageBody(
                twoColumns: true,
                onCustomizeWird: onCustomizeWird,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

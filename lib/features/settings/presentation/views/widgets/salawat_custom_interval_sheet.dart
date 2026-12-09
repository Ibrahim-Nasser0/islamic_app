import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/haptics.dart';
import '../../../../../core/widgets/custom_button.dart';
import '../../../../../core/widgets/custom_text_field.dart';

/// Custom interval entry bottom sheet for Salawat periodic reminder minutes.
class SalawatCustomIntervalSheet extends StatefulWidget {
  final int initialMinutes;
  const SalawatCustomIntervalSheet({super.key, required this.initialMinutes});

  @override
  State<SalawatCustomIntervalSheet> createState() =>
      _SalawatCustomIntervalSheetState();
}

class _SalawatCustomIntervalSheetState
    extends State<SalawatCustomIntervalSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialMinutes}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'salawat_custom_interval_title'.tr(),
            style: TextStyle(fontSize: 15.5.sp, fontWeight: FontWeight.bold),
          ),
          Gap(10.h),
          CustomTextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            hint: 'salawat_custom_interval_hint'.tr(),
          ),
          Gap(14.h),
          CustomButton(
            text: 'confirm_selection'.tr(),
            height: 46.h,
            borderRadius: 14,
            onPressed: () {
              final parsed =
                  int.tryParse(_controller.text.trim()) ?? widget.initialMinutes;
              AppHaptics.medium();
              Navigator.pop(context, parsed.clamp(5, 720));
            },
          ),
        ],
      ),
    );
  }
}

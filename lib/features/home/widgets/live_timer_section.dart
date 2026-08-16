import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../presentation/cubit/home_cubit.dart';
import '../presentation/cubit/home_state.dart';

class LiveTimerSection extends StatefulWidget {
  const LiveTimerSection({super.key});

  @override
  State<LiveTimerSection> createState() => _LiveTimerSectionState();
}

class _LiveTimerSectionState extends State<LiveTimerSection> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // A `setState` tick rather than a stream from the cubit: the elapsed time
    // is purely a function of `now - checkedInAt`, so there is nothing for the
    // cubit to hold — recomputing it here avoids a state class that changes
    // every second for no data reason.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final kid = context.read<HomeCubit>().selectedKidInfo;
        return _ring(
          isCheckedIn: kid?.isCheckedIn ?? false,
          checkedInAt: kid?.activeSession?.checkedInAt,
        );
      },
    );
  }

  Widget _ring({required bool isCheckedIn, DateTime? checkedInAt}) {
    return Stack(
      alignment: Alignment.topRight,
      children: [
        Container(
          width: 250.w,
          height: 250.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.darkGreen, width: 6.w),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'home_live_session_duration'.tr(),
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade700,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                isCheckedIn ? _elapsed(checkedInAt!) : '--:--:--',
                style: TextStyle(
                  fontSize: 36.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                width: 30.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: isCheckedIn ? Colors.lightGreen.shade300 : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                isCheckedIn
                    ? 'home_currently_at_nursery'.tr()
                    : 'home_not_at_nursery'.tr(),
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: const BoxDecoration(
            color: AppColors.lightOrange,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.videocam_outlined, color: AppColors.darkGreen, size: 24.w),
        ),
      ],
    );
  }

  static String _elapsed(DateTime checkedInAt) {
    final duration = DateTime.now().difference(checkedInAt);
    // Never negative: a clock-skewed server timestamp in the future must not
    // render "-00:04:12".
    final clamped = duration.isNegative ? Duration.zero : duration;
    String two(int n) => n.toString().padLeft(2, '0');
    final hours = two(clamped.inHours);
    final minutes = two(clamped.inMinutes.remainder(60));
    final seconds = two(clamped.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }
}

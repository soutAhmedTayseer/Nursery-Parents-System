import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../data/models/schedule_item.dart';
import '../presentation/cubit/schedule_cubit.dart';

class LiveUpdatesSection extends StatelessWidget {
  const LiveUpdatesSection({super.key});

  /// How many finished blocks trail below the current one. The card is one
  /// panel on a scrolling page, not a full history — the whole routine belongs
  /// on a screen of its own.
  static const int _completedShown = 2;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F3ED),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'home_live_updates_title'.tr(),
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  'home_live_badge'.tr(),
                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: AppColors.darkGreen),
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),

          BlocBuilder<ScheduleCubit, ScheduleState>(
            builder: (context, state) {
              if (state is ScheduleLoading || state is ScheduleInitial) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.h),
                  child: const Center(child: CircularProgressIndicator()),
                );
              }
              return _timeline(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _timeline(BuildContext context) {
    final cubit = context.read<ScheduleCubit>();
    final now = nowInUaeMinutes();

    // Outside nursery hours nothing is active, so the next block leads instead
    // — an empty card would read as "the app is broken".
    final headline = cubit.currentAt(now) ?? cubit.upcomingAt(now).firstOrNull;
    final isLive = cubit.currentAt(now) != null;
    final past = cubit.completedAt(now).take(_completedShown).toList();

    if (headline == null && past.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Text(
          'home_live_updates_empty'.tr(),
          style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (headline != null) _headlineRow(headline, isLive, past.isNotEmpty),
        for (final item in past) _pastRow(item),
      ],
    );
  }

  /// The current (or next) block: the tall row with the connector line.
  Widget _headlineRow(ScheduleItem item, bool isLive, bool hasTrailing) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(radius: 16.r, backgroundColor: AppColors.darkGreen, child: Icon(item.icon, color: Colors.white, size: 16.w)),
            if (hasTrailing) Container(width: 1.w, height: 100.h, color: Colors.grey.shade300),
          ],
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isLive ? 'home_current_activity_label'.tr() : 'home_next_activity_label'.tr(),
                style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: Colors.orange.shade700),
              ),
              SizedBox(height: 4.h),
              Text(item.title, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              if (item.description.isNotEmpty) ...[
                SizedBox(height: 4.h),
                Text(item.description, style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary, height: 1.5)),
              ],
              SizedBox(height: 12.h),
              // Photo tiles stay placeholders: a ScheduleItem carries no media
              // and there is no per-activity photo endpoint. See G14.
              Row(
                children: [
                  Container(width: 80.w, height: 80.w, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)), child: Center(child: Icon(Icons.image, color: Colors.grey.shade300))),
                  SizedBox(width: 12.w),
                  Container(width: 80.w, height: 80.w, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(16.r)), child: Center(child: Icon(Icons.photo_library_outlined, color: AppColors.textPrimary))),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// A finished block: compact, greyed, stamped with its start time.
  Widget _pastRow(ScheduleItem item) {
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 16.r, backgroundColor: Colors.grey.shade200, child: Icon(item.icon, color: Colors.grey, size: 16.w)),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.startLabel, style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: Colors.grey)),
                SizedBox(height: 4.h),
                Text(item.title, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                if (item.description.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(item.description, style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

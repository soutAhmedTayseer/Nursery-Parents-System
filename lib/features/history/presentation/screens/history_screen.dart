import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/network/api_error_message.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/attendance_summary.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';
import '../widgets/daily_breakdown_card.dart';
import '../widgets/history_header_card.dart';
import '../widgets/monthly_summary_cards.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<HistoryCubit>()..load(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, state) => _body(context, state),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, HistoryState state) {
    if (state is HistoryLoading || state is HistoryInitial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is HistoryNoKids) {
      return Center(
        child: Text(
          'history_no_kids'.tr(),
          style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
        ),
      );
    }
    if (state is HistoryError) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                apiErrorMessage(state.exception),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
              ),
              SizedBox(height: 16.h),
              TextButton(
                onPressed: context.read<HistoryCubit>().load,
                child: Text('common_retry'.tr()),
              ),
            ],
          ),
        ),
      );
    }

    final loaded = state as HistoryLoaded;
    final days = loaded.summary?.days ?? const <AttendanceDay>[];

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HistoryHeaderCard(),
          SizedBox(height: 24.h),

          const MonthlySummaryCards(),
          SizedBox(height: 32.h),

          // Section Title
          Text('history_daily_breakdown_title'.tr(), style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.grey.shade500, letterSpacing: 1.2)),
          SizedBox(height: 16.h),

          if (days.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 24.h),
              child: Text(
                'history_no_sessions_this_month'.tr(),
                style: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary),
              ),
            )
          else
            for (final day in days) _dayCard(day),

          SizedBox(height: 40.h),
          // Footer Logo Placeholder
          Center(child: Icon(Icons.eco, size: 48.w, color: Colors.grey.shade300)),
          SizedBox(height: 100.h), // لتفادي الـ Bottom Nav
        ],
      ),
    );
  }

  Widget _dayCard(AttendanceDay day) {
    return DailyBreakdownCard(
      date: _formatDate(day.date),
      clockIn: day.checkedInAt,
      clockOut: day.checkedOutAt ?? '--:--',
      totalTime: _formatHours(day.hours),
      overtime: day.overtimeHours > 0 ? '+${_formatHours(day.overtimeHours)}' : null,
    );
  }

  static const _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String _formatDate(DateTime date) =>
      '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';

  static String _formatHours(double hours) {
    final wholeHours = hours.floor();
    final minutes = ((hours - wholeHours) * 60).round();
    return minutes == 0 ? '${wholeHours}h' : '${wholeHours}h ${minutes}m';
  }
}

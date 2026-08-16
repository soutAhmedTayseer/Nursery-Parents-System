import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/kid_balance.dart';
import '../cubit/billing_cubit.dart';
import '../cubit/billing_state.dart';

class ExtraHoursLogContent extends StatelessWidget {
  const ExtraHoursLogContent({super.key});

  static const _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BillingCubit, BillingState>(
      builder: (context, state) {
        final entries = state is BillingLoaded
            ? state.balance?.overtimeEntries ?? const <OvertimeEntry>[]
            : const <OvertimeEntry>[];
        final currency = state is BillingLoaded ? state.balance?.currency : null;
        return _content(entries, currency);
      },
    );
  }

  Widget _content(List<OvertimeEntry> entries, String? currency) {
    return Column(
      children: [
        if (entries.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Text(
              'billing_no_extra_hours'.tr(),
              style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
            ),
          )
        else
          for (final entry in entries) ...[
            _logRow(entry, currency ?? ''),
            SizedBox(height: 16.h),
          ],

        // Info Banner
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F3ED),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20.w),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'billing_extra_hours_note'.tr(),
                  style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _logRow(OvertimeEntry entry, String currency) {
    return Row(
      children: [
        // Date Badge
        Container(
          width: 50.w,
          height: 50.w,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade300)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_months[entry.date.month - 1], style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade500, fontWeight: FontWeight.bold)),
              Text('${entry.date.day}', style: TextStyle(fontSize: 14.sp, color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        SizedBox(width: 16.w),
        // Details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'billing_overtime_hours'.tr(namedArgs: {'hours': _trim(entry.hours)}),
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  SizedBox(width: 4.w),
                  Icon(Icons.info, color: Colors.orange.shade700, size: 14.w),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                'billing_overtime_calculation'.tr(namedArgs: {
                  'hours': _trim(entry.hours),
                  'rate': _trim(entry.rate),
                  'currency': currency,
                }),
                style: TextStyle(fontSize: 10.sp, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        // Price & Status
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(_trim(entry.amount), style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.red.shade700)),
            Text(currency, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: Colors.red.shade700)),
            SizedBox(height: 2.h),
            Text(
              entry.isPaid ? 'billing_status_paid'.tr() : 'billing_status_pending'.tr(),
              style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade500),
            ),
          ],
        ),
      ],
    );
  }

  static String _trim(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(2);
}

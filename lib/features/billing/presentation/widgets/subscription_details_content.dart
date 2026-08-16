import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/kid_balance.dart';
import '../cubit/billing_cubit.dart';
import '../cubit/billing_state.dart';

class SubscriptionDetailsContent extends StatelessWidget {
  const SubscriptionDetailsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BillingCubit, BillingState>(
      builder: (context, state) {
        final balance = state is BillingLoaded ? state.balance : null;
        return _content(balance);
      },
    );
  }

  Widget _content(KidBalance? balance) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F3ED), // اللون الرمادي الفاتح
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: AppColors.darkGreen, width: 4.w)), // الخط الأخضر عالشمال
          ),
          child: balance == null
              ? Text(
                  'billing_no_active_plan'.tr(),
                  style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            balance.planName,
                            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(color: Colors.green.shade200, borderRadius: BorderRadius.circular(8.r)),
                          child: Text('common_active_badge'.tr(), style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'billing_base_fee'.tr(namedArgs: {'amount': _trim(balance.baseFee), 'currency': balance.currency}),
                      style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('billing_next_renewal_label'.tr(), style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary)),
                        Text(
                          balance.planRenewsAt == null
                              ? 'billing_no_renewal_date'.tr()
                              : _formatDate(balance.planRenewsAt!),
                          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  static String _trim(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(2);

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String _formatDate(DateTime date) =>
      '${_months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
}

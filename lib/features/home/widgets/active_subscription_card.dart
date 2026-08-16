import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../data/models/kid_home_info.dart';
import '../presentation/cubit/home_cubit.dart';
import '../presentation/cubit/home_state.dart';

class ActiveSubscriptionCard extends StatelessWidget {
  const ActiveSubscriptionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final subscription = context.read<HomeCubit>().selectedKidInfo?.subscription;
        return _card(subscription);
      },
    );
  }

  Widget _card(SubscriptionSummary? subscription) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.auto_awesome, color: AppColors.darkGreen, size: 20.w),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'home_active_subscription_title'.tr(),
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  Text(
                    subscription?.expiresAt == null
                        ? 'home_subscription_no_expiry'.tr()
                        : 'home_subscription_renewal'.tr(namedArgs: {
                            'days': '${subscription!.expiresAt!.difference(DateTime.now()).inDays}',
                          }),
                    style: TextStyle(fontSize: 10.sp, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const Spacer(),
              Icon(Icons.sell_outlined, color: Colors.grey.shade300, size: 32.w),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subscription?.planName ?? 'home_no_active_plan'.tr(),
                      style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    if (subscription != null)
                      Text(
                        'home_hours_remaining'
                            .tr(namedArgs: {'hours': _trim(subscription.hoursRemaining)}),
                        style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: Colors.orange.shade700),
                      ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                child: Text('home_manage_plan_button'.tr(), style: TextStyle(fontSize: 12.sp, color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _trim(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(1);
}

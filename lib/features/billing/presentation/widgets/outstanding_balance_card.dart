import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/kid_balance.dart';
import '../cubit/billing_cubit.dart';
import '../cubit/billing_state.dart';

class OutstandingBalanceCard extends StatelessWidget {
  const OutstandingBalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BillingCubit, BillingState>(
      builder: (context, state) {
        final balance = state is BillingLoaded ? state.balance : null;
        return _card(balance);
      },
    );
  }

  Widget _card(KidBalance? balance) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32.r),
        gradient: const LinearGradient(
          colors: [Color(0xFF6B9B64), Color(0xFFA5D6A7)], // التدرج الأخضر من الديزاين
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: Colors.green.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'billing_total_outstanding_balance'.tr(),
            style: TextStyle(fontSize: 10.sp, color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          SizedBox(height: 8.h),
          if (balance == null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Text(
                'billing_no_active_plan'.tr(),
                style: TextStyle(fontSize: 14.sp, color: Colors.white),
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _trim(balance.outstanding),
                  style: TextStyle(fontSize: 48.sp, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                SizedBox(width: 8.w),
                Text(
                  balance.currency,
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton.icon(
              // No in-app payment gateway in v1 (contract "Out of scope") — this
              // is informational, matching how the Plans screen's selection is
              // informational rather than a purchase action.
              onPressed: null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                disabledBackgroundColor: Colors.white70,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                elevation: 0,
              ),
              icon: Icon(Icons.payments_outlined, color: AppColors.darkGreen, size: 20.w),
              label: Text(
                'billing_pay_now'.tr(),
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.darkGreen),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _trim(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(2);
}

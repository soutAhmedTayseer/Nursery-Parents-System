import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/network/api_error_message.dart';
import '../../../../core/theme/app_colors.dart';

import '../cubit/billing_cubit.dart';
import '../cubit/billing_state.dart';
import '../widgets/billing_header_selector.dart'; // استدعاء الهيدر الجديد
import '../widgets/expandable_section_card.dart';
import '../widgets/extra_hours_log_content.dart';
import '../widgets/outstanding_balance_card.dart';
import '../widgets/subscription_details_content.dart';

class BillingScreen extends StatelessWidget {
  const BillingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<BillingCubit>()..load(),
      child: BlocBuilder<BillingCubit, BillingState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.background,
            // تم إزالة الـ AppBar بالكامل من هنا
            body: SafeArea( // إضافة SafeArea ضرورية جداً لحماية المحتوى من شريط البطارية
              child: _body(context, state),
            ),
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, BillingState state) {
    if (state is BillingLoading || state is BillingInitial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is BillingNoKids) {
      return Center(
        child: Text(
          'billing_no_kids'.tr(),
          style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
        ),
      );
    }
    if (state is BillingError) {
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
                onPressed: context.read<BillingCubit>().load,
                child: Text('common_retry'.tr()),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. الهيدر المخصص الجديد
          const BillingHeaderSelector(),

          SizedBox(height: 32.h), // مسافة أكبر شوية بين الهيدر والكارت المالي

          // 2. الكارت المالي (Outstanding Balance)
          const OutstandingBalanceCard(),
          SizedBox(height: 24.h),

          // 3. قسم الاشتراك
          ExpandableSectionCard(
            title: 'billing_subscription_details_title'.tr(),
            icon: Icons.calendar_today_outlined,
            content: const SubscriptionDetailsContent(),
          ),
          SizedBox(height: 24.h),

          // 4. قسم الغرامات
          ExpandableSectionCard(
            title: 'billing_extra_hours_title'.tr(),
            icon: Icons.timer_outlined,
            content: const ExtraHoursLogContent(),
          ),

          SizedBox(height: 100.h), // لتفادي الـ Bottom Nav
        ],
      ),
    );
  }
}
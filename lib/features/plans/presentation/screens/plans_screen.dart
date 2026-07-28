import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/plans_cubit.dart';
import '../widgets/daily_plan_tile.dart';
import '../widgets/monthly_plan_card.dart';
import '../widgets/special_offer_card.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PlansCubit(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          centerTitle: false,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.darkGreen, size: 24.w),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('plans_appbar_title'.tr(), style: TextStyle(color: AppColors.textPrimary, fontSize: 20.sp, fontWeight: FontWeight.bold)),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            // شيلنا الـ padding الأفقي من هنا عشان السكرول الأفقي ياخد الشاشة كلها
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Monthly Fees
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('plans_monthly_fees_title'.tr()),
                      MonthlyPlanCard(title: 'plans_plan_3h_3d_title'.tr(), subtitle: 'plans_plan_3h_3d_subtitle'.tr(), price: '600', isPopular: true),
                      MonthlyPlanCard(title: 'plans_plan_3h_5d_title'.tr(), subtitle: 'plans_plan_3h_5d_subtitle'.tr(), price: '1000'),
                      MonthlyPlanCard(title: 'plans_plan_5h_5d_title'.tr(), subtitle: 'plans_plan_5h_5d_subtitle'.tr(), price: '1500'),
                      MonthlyPlanCard(title: 'plans_plan_8h_5d_title'.tr(), subtitle: 'plans_plan_8h_5d_subtitle'.tr(), price: '1750'),
                      MonthlyPlanCard(title: 'plans_plan_fullday_5d_title'.tr(), subtitle: 'plans_plan_fullday_5d_subtitle'.tr(), price: '2000'),
                      SizedBox(height: 16.h),

                      // 2. Daily Subscription Fees
                      _buildSectionTitle('plans_daily_fees_title'.tr()),
                      DailyPlanTile(icon: Icons.schedule, title: 'plans_daily_one_hour_title'.tr(), subtitle: 'plans_daily_one_hour_subtitle'.tr(), price: '35'),
                      DailyPlanTile(icon: Icons.timer, title: 'plans_daily_2_3_hours_title'.tr(), subtitle: 'plans_daily_2_3_hours_subtitle'.tr(), price: '70'),
                      DailyPlanTile(icon: Icons.wb_sunny_outlined, title: 'plans_daily_fullday_title'.tr(), subtitle: 'plans_daily_fullday_subtitle'.tr(), price: '150'),
                      SizedBox(height: 16.h),

                      _buildSectionTitle('plans_special_offers_title'.tr()),
                    ],
                  ),
                ),

                // 3. Special Offers (Horizontal Scroll - Carousel)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(), // أنيميشن السحب الناعم
                  padding: EdgeInsets.symmetric(horizontal: 24.w), // بادينج داخلي للسكرول
                  child: Row(
                    children: [
                      SpecialOfferCard(
                        badgeText: 'plans_offer_limited_time_badge'.tr(),
                        title: 'plans_offer_weekend_title'.tr(),
                        price: 'plans_offer_weekend_price'.tr(),
                        bgColor: const Color(0xFFFFE0B2), // Peach
                        bgIcon: Icons.weekend_outlined, // أيقونة الكنبة
                      ),
                      SizedBox(width: 16.w),
                      SpecialOfferCard(
                        badgeText: 'plans_offer_seasonal_badge'.tr(),
                        title: 'plans_offer_winter_camp_title'.tr(),
                        price: 'plans_offer_winter_camp_price'.tr(),
                        bgColor: const Color(0xFFFFECCC), // Light Orange
                        bgIcon: Icons.ac_unit, // أيقونة ندفة الثلج
                      ),
                      SizedBox(width: 16.w), // مساحة إضافية في الآخر للسكرول
                    ],
                  ),
                ),

                SizedBox(height: 24.h),

                // 4. Notes
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Center(
                    child: Text(
                      'plans_note_text'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade500, fontStyle: FontStyle.italic),
                    ),
                  ),
                ),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h, top: 8.h),
      child: Text(title, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
    );
  }
}
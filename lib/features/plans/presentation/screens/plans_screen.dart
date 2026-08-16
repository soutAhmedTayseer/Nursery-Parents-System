import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nursery_shared/nursery_shared.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/network/api_error_message.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/plan_group.dart';
import '../cubit/plans_cubit.dart';
import '../cubit/plans_state.dart';
import '../widgets/daily_plan_tile.dart';
import '../widgets/monthly_plan_card.dart';
import '../widgets/special_offer_card.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<PlansCubit>()..load(),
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
          child: BlocBuilder<PlansCubit, PlansState>(
            builder: (context, state) {
              if (state is PlansLoading || state is PlansInitial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is PlansError) {
                return _error(context, state.exception);
              }
              return _catalog(context.read<PlansCubit>().groups);
            },
          ),
        ),
      ),
    );
  }

  Widget _error(BuildContext context, ApiException exception) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              apiErrorMessage(exception),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: context.read<PlansCubit>().load,
              child: Text('common_retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _catalog(List<PlanGroup> groups) {
    if (groups.isEmpty) {
      return Center(
        child: Text(
          'plans_empty'.tr(),
          style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
        ),
      );
    }

    return SingleChildScrollView(
      // شيلنا الـ padding الأفقي من هنا عشان السكرول الأفقي ياخد الشاشة كلها
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final group in groups) ..._section(group),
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
    );
  }

  /// A heading plus its plans, drawn per the group's layout.
  ///
  /// The offer carousel scrolls horizontally across the full screen width, so
  /// its section is padded differently from the others — that is why this
  /// returns a list rather than a single padded widget.
  List<Widget> _section(PlanGroup group) {
    final heading = Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: _sectionTitle(group.category),
    );

    return switch (group.layout) {
      PlanLayout.offer => [
          heading,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(), // أنيميشن السحب الناعم
            padding: EdgeInsets.symmetric(horizontal: 24.w), // بادينج داخلي للسكرول
            child: Row(
              children: [
                for (final (index, plan) in group.plans.indexed) ...[
                  SpecialOfferCard(
                    badgeText: plan.badgeText ?? 'plans_offer_default_badge'.tr(),
                    title: plan.name,
                    price: _price(plan),
                    // Cycled by position: the contract stores no colour, and an
                    // offer added later must still get one.
                    bgColor: AppColors
                        .offerPalette[index % AppColors.offerPalette.length],
                    bgIcon: _offerIcon(index),
                  ),
                  SizedBox(width: 16.w), // مساحة إضافية في الآخر للسكرول
                ],
              ],
            ),
          ),
          SizedBox(height: 16.h),
        ],
      PlanLayout.daily => [
          heading,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, plan) in group.plans.indexed)
                  DailyPlanTile(
                    icon: _dailyIcon(index),
                    title: plan.name,
                    subtitle: _subtitle(plan),
                    price: _price(plan),
                  ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ],
      PlanLayout.monthly => [
          heading,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final plan in group.plans)
                  MonthlyPlanCard(
                    title: plan.name,
                    subtitle: _subtitle(plan),
                    price: _price(plan),
                    isPopular: plan.isFeatured,
                  ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ],
    };
  }

  /// Price without the currency: the cards render their own currency label.
  /// Whole prices lose the `.0`, since a catalog reads `600`, not `600.0`.
  static String _price(Plan plan) => plan.price == plan.price.roundToDouble()
      ? plan.price.round().toString()
      : plan.price.toStringAsFixed(2);

  /// Derived from the plan's own numbers.
  ///
  /// The old hardcoded subtitles were marketing copy ("Daily routine
  /// building") and a `Plan` has no description field to carry that. Rather
  /// than invent copy per plan, this states what the plan actually is. A real
  /// `description` field is requested as **G13**.
  static String _subtitle(Plan plan) {
    final hours = plan.hoursPerDay;
    if (hours == null) {
      return 'plans_subtitle_full_day'
          .tr(namedArgs: {'days': '${plan.daysPerCycle}'});
    }
    return 'plans_subtitle_hours_days'.tr(namedArgs: {
      'hours': _trim(hours),
      'days': '${plan.daysPerCycle}',
    });
  }

  static String _trim(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(1);

  // Decorative only, cycled by position — the contract stores no icon.
  static IconData _dailyIcon(int index) => const [
        Icons.schedule,
        Icons.timer,
        Icons.wb_sunny_outlined,
      ][index % 3];

  static IconData _offerIcon(int index) => const [
        Icons.weekend_outlined, // أيقونة الكنبة
        Icons.ac_unit, // أيقونة ندفة الثلج
      ][index % 2];

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h, top: 8.h),
      child: Text(title, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
    );
  }
}

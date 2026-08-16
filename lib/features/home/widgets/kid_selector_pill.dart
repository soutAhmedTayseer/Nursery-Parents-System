import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../data/models/kid_home_info.dart';
import '../presentation/cubit/home_cubit.dart';
import '../presentation/cubit/home_state.dart';

class KidSelectorPill extends StatelessWidget {
  const KidSelectorPill({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        return _pill(context, cubit.kids, cubit.selectedKidInfo);
      },
    );
  }

  Widget _pill(BuildContext context, List<KidHomeInfo> kids, KidHomeInfo? selected) {
    // First name only: the pill is a chip, and a full name overflows it.
    final displayName = selected?.kid.fullName.split(' ').first ?? '';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The chevron was always drawn; this makes it do what it promises.
        // Rendering the existing container as the button's child keeps the
        // pill pixel-identical.
        PopupMenuButton<String>(
          enabled: kids.length > 1,
          onSelected: context.read<HomeCubit>().selectKid,
          itemBuilder: (context) => [
            for (final info in kids)
              PopupMenuItem<String>(
                value: info.kid.id,
                child: Text(info.kid.fullName),
              ),
          ],
          padding: EdgeInsets.zero,
          position: PopupMenuPosition.under,
          child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8.w,
                height: 8.w,
                decoration: const BoxDecoration(
                  color: AppColors.darkGreen,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'kid_selector_watching'.tr(namedArgs: {'name': displayName}),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(width: 4.w),
              Icon(
                Icons.keyboard_arrow_down,
                size: 20.w,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
        ),

        SizedBox(width: 12.w),

        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.enrollChild);
          },
          child: Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.darkGreen.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(Icons.add, size: 20.w, color: AppColors.darkGreen),
          ),
        ),
      ],
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../home/data/models/kid_home_info.dart';
import '../cubit/billing_cubit.dart';
import '../cubit/billing_state.dart';

class BillingHeaderSelector extends StatelessWidget {
  const BillingHeaderSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BillingCubit, BillingState>(
      builder: (context, state) {
        if (state is! BillingLoaded) return const SizedBox();
        return _header(context, state.kids, state.selectedKid);
      },
    );
  }

  Widget _header(BuildContext context, List<KidHomeInfo> kids, KidHomeInfo selected) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. الجزء الأيسر: النصوص
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'billing_for_label'.tr(),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              selected.kid.fullName,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 24.sp, // كبرنا الخط شوية لأنه بقى في جسم الشاشة
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        // 2. الجزء الأيمن: صورة الطفل والـ Dropdown
        PopupMenuButton<String>(
          enabled: kids.length > 1,
          offset: const Offset(0, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          color: Colors.white,
          elevation: 4,
          onSelected: context.read<BillingCubit>().changeChild,
          itemBuilder: (context) {
            return kids
                .map((info) => PopupMenuItem<String>(
                      value: info.kid.id,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16.r,
                            backgroundColor: Colors.green.shade50,
                            backgroundImage: info.kid.photoUrl.isEmpty
                                ? null
                                : NetworkImage(info.kid.photoUrl),
                            onBackgroundImageError: (_, __) {},
                            child: info.kid.photoUrl.isEmpty
                                ? Icon(Icons.face, size: 20.w, color: AppColors.darkGreen)
                                : null,
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            info.kid.fullName,
                            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ))
                .toList();
          },
          // الصورة الأساسية اللي بنضغط عليها
          child: Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.shade100, width: 2), // إطار خفيف شيك
            ),
            child: CircleAvatar(
              radius: 24.r,
              backgroundColor: Colors.green.shade50,
              backgroundImage:
                  selected.kid.photoUrl.isEmpty ? null : NetworkImage(selected.kid.photoUrl),
              onBackgroundImageError: (_, __) {},
              child: selected.kid.photoUrl.isEmpty
                  ? Icon(Icons.face, size: 28.w, color: AppColors.darkGreen)
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

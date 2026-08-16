import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../home/data/models/kid_home_info.dart';
import '../../data/models/month_label.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';

class HistoryHeaderCard extends StatelessWidget {
  const HistoryHeaderCard({super.key});

  void _showMonthPicker(BuildContext context, HistoryCubit cubit) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent, // عشان نقدر نعمل حواف دائرية
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 24.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32.r),
              topRight: Radius.circular(32.r),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // بياخد مساحة المحتوى بس
            children: [
              Text(
                'history_select_month'.tr(),
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              SizedBox(height: 16.h),
              // قائمة الشهور
              ...cubit.availableMonths.map((month) {
                bool isSelected = month == cubit.selectedMonth;
                return ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 32.w),
                  title: Text(
                    monthLabel(month),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? AppColors.darkGreen : AppColors.textPrimary,
                    ),
                  ),
                  // أيقونة صح جنب الشهر المختار حالياً
                  trailing: isSelected ? Icon(Icons.check_circle, color: AppColors.darkGreen, size: 24.w) : null,
                  onTap: () {
                    cubit.changeMonth(month);
                    Navigator.pop(context); // قفل الشيت بعد الاختيار بانيميشن
                  },
                );
              }),
              SizedBox(height: 20.h),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) {
        if (state is! HistoryLoaded) return const SizedBox();
        final cubit = context.read<HistoryCubit>();
        return _card(context, cubit, state.kids, state.selectedKid, state.selectedMonth);
      },
    );
  }

  Widget _card(
    BuildContext context,
    HistoryCubit cubit,
    List<KidHomeInfo> kids,
    KidHomeInfo selected,
    String selectedMonth,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Month Selector (Custom Animated Trigger)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'history_viewing_records_for'.tr(),
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4.h),

              // ده الزرار الجديد اللي هيظهر مكان الـ Dropdown القديم
              GestureDetector(
                onTap: () => _showMonthPicker(context, cubit),
                child: Container(
                  color: Colors.transparent, // ضروري عشان يخلي الـ Row كلها قابلة للضغط
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Row(
                    children: [
                      Text(
                        monthLabel(selectedMonth),
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Icon(Icons.keyboard_arrow_down, color: AppColors.darkGreen, size: 20.w),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // 2. Child Avatar Selector (PopupMenuButton)
          PopupMenuButton<String>(
            enabled: kids.length > 1,
            offset: const Offset(0, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            color: Colors.white,
            elevation: 4,
            onSelected: cubit.changeChild,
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
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList();
            },
            child: Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.green.shade100, width: 2),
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
      ),
    );
  }
}

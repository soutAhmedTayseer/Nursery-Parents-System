import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(Icons.menu, size: 28.w, color: AppColors.darkGreen),
        Text(
          'Wildwood Nursery',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
        CircleAvatar(
          radius: 20.r,
          backgroundColor: AppColors.lightOrange,
          child: Icon(Icons.person, color: AppColors.darkGreen),
        ),
      ],
    );
  }
}
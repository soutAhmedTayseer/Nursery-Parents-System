import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/routes/app_routes.dart';

class GlobalAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlobalAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0, // عشان لونه ميتغيرش لما نعمل Scroll
      centerTitle: true,
      // أيقونة المنيو لفتح الـ Drawer
      leading: IconButton(
        icon: Icon(Icons.menu, size: 28.w, color: AppColors.darkGreen),
        onPressed: () {
          Scaffold.of(context).openDrawer();
        },
      ),
      title: Text(
        'Wildwood Nursery',
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.darkGreen,
        ),
      ),
      // أيقونة البروفايل للـ Navigation
      actions: [
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.profile);
          },
          child: Padding(
            padding: EdgeInsets.only(right: 24.w),
            child: CircleAvatar(
              radius: 20.r,
              backgroundColor: AppColors.lightOrange,
              child: Icon(Icons.person, color: AppColors.darkGreen),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
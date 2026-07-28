import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'support_list_tile.dart';

class SupportOptionsCard extends StatelessWidget {
  const SupportOptionsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // مسافات داخلية للكارت
      padding: EdgeInsets.only(top: 24.h, left: 20.w, right: 20.w, bottom: 4.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          SupportListTile(
            icon: Icons.phone_in_talk_outlined,
            title: 'profile_call_us_title'.tr(),
            subtitle: 'profile_call_us_subtitle'.tr(),
          ),
          SupportListTile(
            icon: Icons.chat_bubble_outline,
            title: 'profile_whatsapp_title'.tr(),
            subtitle: 'profile_whatsapp_subtitle'.tr(),
          ),
          SupportListTile(
            icon: Icons.access_time,
            title: 'profile_working_hours_title'.tr(),
            subtitle: 'profile_working_hours_subtitle'.tr(),
            trailingIcon: Icons.info_outline,
          ),
        ],
      ),
    );
  }
}
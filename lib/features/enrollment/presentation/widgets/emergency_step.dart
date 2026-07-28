import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'enrollment_text_field.dart';
import 'section_header.dart';

class EmergencyStep extends StatelessWidget {
  const EmergencyStep({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      children: [
        SectionHeader(icon: Icons.medical_services, title: 'enrollment_section_emergency'.tr(), bgColor: Colors.green.shade800, iconColor: Colors.white),
        EnrollmentTextField(label: 'enrollment_label_emergency_name'.tr(), hintText: 'enrollment_hint_emergency_name'.tr()),
        EnrollmentTextField(label: 'enrollment_label_emergency_number'.tr(), hintText: 'enrollment_hint_emergency_number'.tr()),

        SizedBox(height: 80.h),
        // Footer Logo
        Center(
          child: Column(
            children: [
              Icon(Icons.eco, color: Colors.grey.shade400, size: 48.w),
              SizedBox(height: 8.h),
              Text(
                  'enrollment_footer_nature_led'.tr(),
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey, letterSpacing: 2)
              ),
            ],
          ),
        )
      ],
    );
  }
}
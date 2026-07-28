import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'enrollment_text_field.dart';
import 'section_header.dart';

class ChildInfoStep extends StatelessWidget {
  const ChildInfoStep({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      children: [
        SectionHeader(icon: Icons.face, title: 'enrollment_section_child_info'.tr(), bgColor: Colors.green.shade100, iconColor: Colors.green.shade800),
        EnrollmentTextField(label: 'enrollment_label_child_name'.tr(), hintText: 'enrollment_hint_child_name'.tr()),
        Row(
          children: [
            Expanded(child: EnrollmentTextField(label: 'enrollment_label_dob'.tr(), hintText: 'enrollment_hint_dob'.tr())),
            SizedBox(width: 16.w),
            Expanded(child: EnrollmentTextField(label: 'enrollment_label_nationality'.tr(), hintText: 'enrollment_hint_nationality'.tr())),
          ],
        ),
        EnrollmentTextField(
          label: 'enrollment_label_allergies'.tr(),
          hintText: 'enrollment_hint_allergies'.tr(),
          isHighlight: true,
        ),
        EnrollmentTextField(label: 'enrollment_label_religion'.tr(), hintText: 'enrollment_hint_religion'.tr()),
        EnrollmentTextField(label: 'enrollment_label_home_address'.tr(), hintText: 'enrollment_hint_home_address'.tr()),
      ],
    );
  }
}
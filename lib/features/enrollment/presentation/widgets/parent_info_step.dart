import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'enrollment_text_field.dart';
import 'section_header.dart';

class ParentInfoStep extends StatelessWidget {
  final String parentType;
  final IconData icon;

  const ParentInfoStep({super.key, required this.parentType, required this.icon});

  bool get _isMother => parentType == 'Mother';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      children: [
        SectionHeader(
          icon: icon,
          title: _isMother ? 'enrollment_section_mother'.tr() : 'enrollment_section_father'.tr(),
          bgColor: Colors.orange.shade100,
          iconColor: Colors.orange.shade800,
        ),
        EnrollmentTextField(
          label: _isMother ? 'enrollment_label_mother_phone'.tr() : 'enrollment_label_father_phone'.tr(),
          hintText: 'enrollment_hint_phone'.tr(),
        ),
        EnrollmentTextField(label: 'enrollment_label_contact_email'.tr(), hintText: 'enrollment_hint_contact_email'.tr()),
        EnrollmentTextField(label: 'enrollment_label_occupation'.tr(), hintText: 'enrollment_hint_occupation'.tr()),
        EnrollmentTextField(label: 'enrollment_label_job_title'.tr(), hintText: 'enrollment_hint_job_title'.tr()),
        EnrollmentTextField(label: 'enrollment_label_company_name'.tr(), hintText: 'enrollment_hint_company_name'.tr()),
        EnrollmentTextField(label: 'enrollment_label_work_phone'.tr(), hintText: 'enrollment_hint_work_phone'.tr()),
        EnrollmentTextField(label: 'enrollment_label_address'.tr(), hintText: 'enrollment_hint_address'.tr()),
      ],
    );
  }
}
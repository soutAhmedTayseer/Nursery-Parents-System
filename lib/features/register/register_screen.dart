import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nursery_parents_system/features/register/presentation/cubit/register_cubit.dart';
import 'package:nursery_parents_system/features/register/presentation/cubit/register_state.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/social_auth_button.dart';
import '../../core/widgets/custom_text_field.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegisterCubit(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  Icon(Icons.park, size: 48.w, color: AppColors.primaryGreen),
                  SizedBox(height: 8.h),
                  Text(
                    'common_brand_name'.tr(),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryGreen,
                      letterSpacing: 1.5,
                    ),
                  ),
                  SizedBox(height: 30.h),

                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(28.w),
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
                        Text(
                          'register_create_account'.tr(),
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 24.h),

                        CustomTextField(label: 'register_full_name_label'.tr(), hintText: 'register_full_name_hint'.tr()),
                        SizedBox(height: 16.h),
                        CustomTextField(label: 'register_email_label'.tr(), hintText: 'login_email_hint'.tr()),
                        SizedBox(height: 16.h),

                        BlocBuilder<RegisterCubit, RegisterState>(
                          builder: (context, state) {
                            final cubit = context.read<RegisterCubit>();
                            return Column(
                              children: [
                                CustomTextField(
                                  label: 'login_password_label'.tr(),
                                  hintText: 'login_password_hint'.tr(),
                                  isObscure: cubit.isPasswordObscure,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      cubit.isPasswordObscure ? Icons.visibility_off : Icons.visibility,
                                      color: Colors.grey, size: 20.w,
                                    ),
                                    onPressed: () => cubit.togglePasswordVisibility(),
                                  ),
                                ),
                                SizedBox(height: 16.h),
                                CustomTextField(
                                  label: 'register_confirm_password_label'.tr(),
                                  hintText: 'login_password_hint'.tr(),
                                  isObscure: cubit.isConfirmPasswordObscure,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      cubit.isConfirmPasswordObscure ? Icons.visibility_off : Icons.visibility,
                                      color: Colors.grey, size: 20.w,
                                    ),
                                    onPressed: () => cubit.toggleConfirmPasswordVisibility(),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        SizedBox(height: 32.h),
                        SizedBox(
                          width: double.infinity,
                          height: 56.h,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryGreen,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                              elevation: 0,
                            ),
                            child: Text(
                              'register_button'.tr(),
                              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // زرار جوجل
                        SocialAuthButton(onPressed: () {}),
                      ],
                    ),
                  ),

                  SizedBox(height: 30.h),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Text('register_already_member'.tr(), style: TextStyle(fontSize: 10.sp, color: Colors.grey)),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, AppRoutes.login);
                    },
                    child: Text(
                      'register_login_to_account'.tr(),
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
                    ),
                  ),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
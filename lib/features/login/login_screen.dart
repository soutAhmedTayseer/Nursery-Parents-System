import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nursery_parents_system/features/login/presentation/cubit/login_cubit.dart';
import 'package:nursery_parents_system/features/login/presentation/cubit/login_state.dart';
import 'package:nursery_parents_system/core/widgets/custom_text_field.dart';
import 'package:nursery_parents_system/core/widgets/social_auth_button.dart'; // Import for Google Button
import 'package:nursery_parents_system/core/routes/app_routes.dart'; // Import for Routing
import '../../core/di/injection.dart';
import '../../core/network/api_error_message.dart';
import '../../../../core/theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<LoginCubit>(),
      child: BlocListener<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccess) {
            Navigator.pushReplacementNamed(context, AppRoutes.mainLayout);
          } else if (state is LoginError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(apiErrorMessage(state.exception))),
              );
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    SizedBox(height: 40.h),
                    // Logo Section
                    Icon(Icons.park, size: 48.w, color: AppColors.primaryGreen), // Placeholder for Tree icon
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
                    SizedBox(height: 40.h),

                    // Login Card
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
                            'login_welcome_back'.tr(),
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'login_subtitle'.tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          SizedBox(height: 32.h),

                          // Inputs
                          CustomTextField(
                            label: 'login_email_label'.tr(),
                            hintText: 'login_email_hint'.tr(),
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          SizedBox(height: 20.h),

                          BlocBuilder<LoginCubit, LoginState>(
                            builder: (context, state) {
                              final cubit = context.read<LoginCubit>();
                              return CustomTextField(
                                label: 'login_password_label'.tr(),
                                hintText: 'login_password_hint'.tr(),
                                isObscure: cubit.isPasswordObscure,
                                controller: _password,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    cubit.isPasswordObscure ? Icons.visibility_off : Icons.visibility,
                                    color: Colors.grey,
                                    size: 20.w,
                                  ),
                                  onPressed: () => cubit.togglePasswordVisibility(),
                                ),
                              );
                            },
                          ),

                          SizedBox(height: 32.h),

                          // Login Button
                          SizedBox(
                            width: double.infinity,
                            height: 56.h,
                            child: BlocBuilder<LoginCubit, LoginState>(
                              builder: (context, state) {
                                final isLoading = state is LoginLoading;
                                return ElevatedButton(
                                  // Disabled while in flight so a second tap
                                  // cannot fire a second login.
                                  onPressed: isLoading
                                      ? null
                                      : () => context.read<LoginCubit>().login(
                                            _email.text,
                                            _password.text,
                                          ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryGreen,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20.r),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: isLoading
                                      // Sized to the label's line height so the
                                      // button does not resize mid-request.
                                      ? SizedBox(
                                          width: 20.w,
                                          height: 20.w,
                                          child: const CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          'login_button'.tr(),
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                );
                              },
                            ),
                          ),
                          SizedBox(height: 24.h),

                          // Forgot Password
                          TextButton(
                            onPressed: () {},
                            child: Text(
                              'login_forgot_password'.tr(),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.brownLink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(height: 10.h),

                          SocialAuthButton(onPressed: () {}),
                        ],
                      ),
                    ),

                    SizedBox(height: 40.h),

                    // Bottom Section
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Text(
                            'login_new_here'.tr(),
                            style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    TextButton(
                      onPressed: () {
                        // الانتقال لشاشة الـ Register
                        Navigator.pushReplacementNamed(context, AppRoutes.register);
                      },
                      child: Text(
                        'login_join_family'.tr(),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

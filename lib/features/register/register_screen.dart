import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nursery_parents_system/features/register/presentation/cubit/register_cubit.dart';
import 'package:nursery_parents_system/features/register/presentation/cubit/register_state.dart';
import '../../core/di/injection.dart';
import '../../core/network/api_error_message.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/social_auth_button.dart';
import '../../core/widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<RegisterCubit>(),
      child: BlocListener<RegisterCubit, RegisterState>(
        listener: (context, state) {
          if (state is RegisterSuccess) {
            // Registration returns tokens, so the guardian is already signed
            // in — sending them back to login would make them type it twice.
            Navigator.pushReplacementNamed(context, AppRoutes.mainLayout);
          } else if (state is RegisterError) {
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

                          CustomTextField(
                            label: 'register_full_name_label'.tr(),
                            hintText: 'register_full_name_hint'.tr(),
                            controller: _fullName,
                          ),
                          SizedBox(height: 16.h),
                          CustomTextField(
                            label: 'register_email_label'.tr(),
                            hintText: 'login_email_hint'.tr(),
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                          ),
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
                                    controller: _password,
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
                                    controller: _confirmPassword,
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
                            child: BlocBuilder<RegisterCubit, RegisterState>(
                              builder: (context, state) {
                                final isLoading = state is RegisterLoading;
                                return ElevatedButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => context.read<RegisterCubit>().register(
                                            fullName: _fullName.text,
                                            email: _email.text,
                                            password: _password.text,
                                            confirmPassword: _confirmPassword.text,
                                          ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryGreen,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                    elevation: 0,
                                  ),
                                  child: isLoading
                                      ? SizedBox(
                                          width: 20.w,
                                          height: 20.w,
                                          child: const CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          'register_button'.tr(),
                                          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
                                        ),
                                );
                              },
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
      ),
    );
  }
}

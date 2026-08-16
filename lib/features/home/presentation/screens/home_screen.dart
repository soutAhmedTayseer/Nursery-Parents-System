import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/network/api_error_message.dart';
import '../../widgets/active_subscription_card.dart';
import '../../widgets/kid_selector_pill.dart';
import '../../widgets/live_timer_section.dart';
import '../../widgets/live_updates_section.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../cubit/schedule_cubit.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<HomeCubit>()..load()),
        // Separate: the routine is the same for every child, so it must not
        // reload when the kid selector changes.
        BlocProvider(create: (context) => sl<ScheduleCubit>()..load()),
      ],
      child: BlocListener<HomeCubit, HomeState>(
        listenWhen: (_, state) => state is HomeError,
        listener: (context, state) {
          // The home screen reserves no space for an inline error, so the retry
          // rides on the snackbar rather than becoming a new layout.
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(apiErrorMessage((state as HomeError).exception)),
                action: SnackBarAction(
                  label: 'common_retry'.tr(),
                  onPressed: context.read<HomeCubit>().load,
                ),
              ),
            );
        },
        child: _body(),
      ),
    );
  }

  Widget _body() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 24.h),
            const KidSelectorPill(),
            SizedBox(height: 32.h),
            const LiveTimerSection(),
            SizedBox(height: 32.h),
            const ActiveSubscriptionCard(),
            SizedBox(height: 24.h),
            const LiveUpdatesSection(),
            SizedBox(height: 100.h),
          ],
        ),
      ),
    );
  }
}
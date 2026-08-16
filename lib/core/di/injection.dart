import 'package:get_it/get_it.dart';
import 'package:nursery_shared/nursery_shared.dart';

import '../../features/auth/data/repositories/api_auth_repository.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/home/data/repositories/api_kids_repository.dart';
import '../../features/home/data/repositories/fake_kids_repository.dart';
import '../../features/home/data/repositories/kids_repository.dart';
import '../../features/home/data/repositories/api_schedule_repository.dart';
import '../../features/home/data/repositories/fake_schedule_repository.dart';
import '../../features/home/data/repositories/schedule_repository.dart';
import '../../features/billing/data/repositories/api_balance_repository.dart';
import '../../features/billing/data/repositories/balance_repository.dart';
import '../../features/billing/data/repositories/fake_balance_repository.dart';
import '../../features/billing/presentation/cubit/billing_cubit.dart';
import '../../features/enrollment/presentation/cubit/enrollment_cubit.dart';
import '../../features/history/data/repositories/api_attendance_repository.dart';
import '../../features/history/data/repositories/attendance_repository.dart';
import '../../features/history/data/repositories/fake_attendance_repository.dart';
import '../../features/history/presentation/cubit/history_cubit.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/home/presentation/cubit/schedule_cubit.dart';
import '../../features/login/presentation/cubit/login_cubit.dart';
import '../../features/plans/data/repositories/api_plans_repository.dart';
import '../../features/plans/data/repositories/fake_plans_repository.dart';
import '../../features/plans/data/repositories/plans_repository.dart';
import '../../features/plans/presentation/cubit/plans_cubit.dart';
import '../../features/profile/data/repositories/api_guardian_repository.dart';
import '../../features/profile/data/repositories/fake_guardian_repository.dart';
import '../../features/profile/data/repositories/guardian_repository.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/register/presentation/cubit/register_cubit.dart';
import '../../features/splash/presentation/cubit/splash_cubit.dart';
import '../testing/fake_failure_switch.dart';

final GetIt sl = GetIt.instance;

/// Forces every repository back onto its fake implementation.
///
/// Integration lands one feature at a time: a phase flips its own registration
/// below to the API implementation while the rest keep running on fakes, so
/// each phase ships independently. `--dart-define=USE_FAKES=true` overrides the
/// lot and runs the app fully offline — which is also how widget tests boot it.
const useFakes = bool.fromEnvironment('USE_FAKES');

/// Wires the whole app.
///
/// A registration still reading `Fake<X>Repository()` unconditionally has not
/// been integrated yet; one reading the [useFakes] ternary has.
Future<void> setupLocator({required String baseUrl}) async {
  if (sl.isRegistered<ApiClient>()) return;

  // --- Infrastructure ---
  sl.registerLazySingleton<TokenStorage>(() => SecureTokenStorage());
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(baseUrl: baseUrl, tokenStorage: sl<TokenStorage>()),
  );
  sl.registerLazySingleton<FakeFailureSwitch>(() => FakeFailureSwitch());

  // --- Auth (integrated: P1) ---
  sl.registerLazySingleton<AuthRepository>(
    () => useFakes
        ? FakeAuthRepository(
            tokenStorage: sl<TokenStorage>(),
            failureSwitch: sl<FakeFailureSwitch>(),
          )
        : ApiAuthRepository(
            client: sl<ApiClient>(),
            tokenStorage: sl<TokenStorage>(),
          ),
  );

  // --- Guardian profile (integrated: P2) ---
  sl.registerLazySingleton<GuardianRepository>(
    () => useFakes
        ? FakeGuardianRepository(failureSwitch: sl<FakeFailureSwitch>())
        : ApiGuardianRepository(sl<ApiClient>()),
  );

  // --- Kids (integrated: P3, read side only — see G12) ---
  sl.registerLazySingleton<KidsRepository>(
    () => useFakes
        ? FakeKidsRepository(failureSwitch: sl<FakeFailureSwitch>())
        : ApiKidsRepository(sl<ApiClient>()),
  );

  // --- Plans catalog (integrated: P4, read only — see G6) ---
  sl.registerLazySingleton<PlansRepository>(
    () => useFakes
        ? FakePlansRepository(failureSwitch: sl<FakeFailureSwitch>())
        : ApiPlansRepository(sl<ApiClient>()),
  );

  // --- Daily routine (integrated: P8) ---
  sl.registerLazySingleton<ScheduleRepository>(
    () => useFakes
        ? FakeScheduleRepository(failureSwitch: sl<FakeFailureSwitch>())
        : ApiScheduleRepository(sl<ApiClient>()),
  );

  // --- Billing (integrated: continuation of P6, G1) ---
  sl.registerLazySingleton<BalanceRepository>(
    () => useFakes
        ? FakeBalanceRepository(failureSwitch: sl<FakeFailureSwitch>())
        : ApiBalanceRepository(sl<ApiClient>()),
  );

  // --- Attendance history (integrated: continuation of P5, G2) ---
  sl.registerLazySingleton<AttendanceRepository>(
    () => useFakes
        ? FakeAttendanceRepository(failureSwitch: sl<FakeFailureSwitch>())
        : ApiAttendanceRepository(sl<ApiClient>()),
  );

  // --- Cubits ---
  sl.registerFactory<HomeCubit>(() => HomeCubit(sl()));
  sl.registerFactory<EnrollmentCubit>(() => EnrollmentCubit(sl()));
  sl.registerFactory<HistoryCubit>(() => HistoryCubit(sl(), sl()));
  sl.registerFactory<BillingCubit>(() => BillingCubit(sl(), sl()));
  sl.registerFactory<ScheduleCubit>(() => ScheduleCubit(sl()));
  sl.registerFactory<PlansCubit>(() => PlansCubit(sl()));
  sl.registerFactory<LoginCubit>(() => LoginCubit(sl()));
  sl.registerFactory<RegisterCubit>(() => RegisterCubit(sl()));
  sl.registerFactory<SplashCubit>(() => SplashCubit(sl()));
  sl.registerFactory<ProfileCubit>(() => ProfileCubit(sl(), sl()));
}

import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import '../network/api_client.dart';

// Auth Imports
import '../../features/auth/data/datasources/auth_remote_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';

// Dashboard Imports
import '../../features/dashboard/data/datasources/dashboard_remote_source.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/domain/usecases/get_media_content_usecase.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ==========================================
  // Core & Network Dependecies
  // ==========================================
  sl.registerLazySingleton<Dio>(() => Dio());
  sl.registerLazySingleton<ApiClient>(() => ApiClient(dio: sl<Dio>()));

  // ==========================================
  // Auth Feature
  // ==========================================
  // Data Sources
  sl.registerLazySingleton<AuthRemoteSource>(
    () => AuthRemoteSourceImpl(),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteSource: sl<AuthRemoteSource>()),
  );

  // Use Cases
  sl.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(repository: sl<AuthRepository>()),
  );

  // Cubits (Factory to create new instances when requested)
  sl.registerFactory<AuthCubit>(
    () => AuthCubit(
      loginUseCase: sl<LoginUseCase>(),
      authRepository: sl<AuthRepository>(),
    ),
  );

  // ==========================================
  // Dashboard Feature
  // ==========================================
  // Data Sources
  sl.registerLazySingleton<DashboardRemoteSource>(
    () => DashboardRemoteSourceImpl(),
  );

  // Repositories
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(remoteSource: sl<DashboardRemoteSource>()),
  );

  // Use Cases
  sl.registerLazySingleton<GetMediaContentUseCase>(
    () => GetMediaContentUseCase(repository: sl<DashboardRepository>()),
  );

  // Cubits
  sl.registerFactory<DashboardCubit>(
    () => DashboardCubit(
      getMediaContentUseCase: sl<GetMediaContentUseCase>(),
    ),
  );
}

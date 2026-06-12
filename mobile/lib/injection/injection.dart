import 'package:get_it/get_it.dart';

import '../core/network/dio_client.dart';
import '../core/storage/token_storage.dart';
import '../data/datasources/assistant_remote_datasource.dart';
import '../data/datasources/auth_remote_datasource.dart';
import '../data/datasources/course_remote_datasource.dart';
import '../data/repositories/assistant_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/course_repository.dart';
import '../presentation/cubits/auth/auth_cubit.dart';
import '../presentation/cubits/bot_builder/bot_builder_cubit.dart';
import '../presentation/cubits/catalog/catalog_cubit.dart';
import '../presentation/cubits/certificates/certificates_cubit.dart';
import '../presentation/cubits/course/course_cubit.dart';
import '../presentation/cubits/course_detail/course_detail_cubit.dart';
import '../presentation/cubits/lab/lab_cubit.dart';
import '../presentation/cubits/learning/learning_cubit.dart';
import '../presentation/cubits/tutor/tutor_cubit.dart';

/// Global service locator.
final sl = GetIt.instance;

/// Wires up singletons and factories. Call once in `main()` before `runApp`.
///
/// - Core/network/storage/data-source/repository: lazy singletons (shared).
/// - [AuthCubit]: singleton (single source of truth for the whole app).
/// - Other cubits: factories so each screen gets a fresh instance.
Future<void> configureDependencies() async {
  // Core
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage());
  sl.registerLazySingleton<DioClient>(() => DioClient(sl()));

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<CourseRemoteDataSource>(
    () => CourseRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<AssistantRemoteDataSource>(
    () => AssistantRemoteDataSource(sl()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepository(sl(), sl(), sl()),
  );
  sl.registerLazySingleton<CourseRepository>(() => CourseRepository(sl()));
  sl.registerLazySingleton<AssistantRepository>(
    () => AssistantRepository(sl()),
  );

  // Cubits / Blocs
  sl.registerLazySingleton<AuthCubit>(() => AuthCubit(sl()));
  sl.registerFactory<CourseCubit>(() => CourseCubit(sl()));
  sl.registerFactory<CatalogCubit>(() => CatalogCubit(sl()));
  sl.registerFactory<LearningCubit>(() => LearningCubit(sl()));
  sl.registerFactory<CertificatesCubit>(() => CertificatesCubit(sl()));
  sl.registerFactoryParam<CourseDetailCubit, String, void>(
    (slug, _) => CourseDetailCubit(sl(), slug),
  );
  sl.registerFactory<TutorCubit>(() => TutorCubit(sl()));
  sl.registerFactory<LabCubit>(() => LabCubit(sl()));
  sl.registerFactoryParam<BotBuilderCubit, int, void>(
    (id, _) => BotBuilderCubit(sl(), id),
  );
}

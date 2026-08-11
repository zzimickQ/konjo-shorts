import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../app_router.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/profile_cubit.dart';
import '../../features/catalog/data/repositories/movie_repository.dart';
import '../../features/catalog/presentation/bloc/catalog_cubit.dart';
import '../../features/catalog/presentation/bloc/movie_detail_cubit.dart';
import '../locale/locale_cubit.dart';
import '../locale/locale_storage.dart';
import '../network/dio_client.dart';
import '../network/token_storage.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt.registerLazySingleton<TokenStorage>(TokenStorage.new);

  getIt.registerLazySingleton<LocaleStorage>(LocaleStorage.new);

  getIt.registerLazySingleton<LocaleCubit>(
    () => LocaleCubit(getIt<LocaleStorage>()),
  );

  getIt.registerLazySingleton<Dio>(
    () => buildDio(getIt<TokenStorage>()),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(getIt<Dio>(), getIt<TokenStorage>()),
  );

  getIt.registerLazySingleton<MovieRepository>(
    () => MovieRepository(getIt<Dio>()),
  );

  getIt.registerLazySingleton<AuthBloc>(
    () => AuthBloc(getIt<AuthRepository>()),
  );

  getIt.registerFactory<ProfileCubit>(
    () => ProfileCubit(getIt<AuthRepository>(), getIt<AuthBloc>()),
  );

  getIt.registerLazySingleton<CatalogCubit>(
    () => CatalogCubit(getIt<MovieRepository>()),
  );

  getIt.registerFactory<MovieDetailCubit>(
    () => MovieDetailCubit(getIt<MovieRepository>()),
  );

  getIt.registerLazySingleton<AppRouter>(
    () => AppRouter(getIt<AuthBloc>()),
  );
}

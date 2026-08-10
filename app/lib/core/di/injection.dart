import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../app_router.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../network/dio_client.dart';
import '../network/token_storage.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt.registerLazySingleton<TokenStorage>(TokenStorage.new);

  getIt.registerLazySingleton<Dio>(
    () => buildDio(getIt<TokenStorage>()),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(getIt<Dio>(), getIt<TokenStorage>()),
  );

  getIt.registerLazySingleton<AuthBloc>(
    () => AuthBloc(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<AppRouter>(
    () => AppRouter(getIt<AuthBloc>()),
  );
}

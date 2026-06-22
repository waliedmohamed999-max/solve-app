import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/secure_token_storage.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_merchant.dart';
import '../../features/auth/domain/usecases/logout_merchant.dart';
import '../../features/auth/domain/usecases/restore_session.dart';
import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/orders/data/datasources/orders_remote_data_source.dart';
import '../../features/orders/data/repositories/orders_repository_impl.dart';
import '../../features/orders/domain/repositories/orders_repository.dart';
import '../../features/orders/domain/usecases/get_order_details.dart';
import '../../features/orders/domain/usecases/update_order_status.dart';
import '../../features/orders/presentation/bloc/order_details_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl
    ..registerLazySingleton<SecureTokenStorage>(SecureTokenStorage.new)
    ..registerLazySingleton<Dio>(
      () => ApiClient.create(tokenStorage: sl<SecureTokenStorage>()),
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl<Dio>()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: sl<AuthRemoteDataSource>(),
        tokenStorage: sl<SecureTokenStorage>(),
      ),
    )
    ..registerLazySingleton<LoginMerchant>(
      () => LoginMerchant(sl<AuthRepository>()),
    )
    ..registerLazySingleton<LogoutMerchant>(
      () => LogoutMerchant(sl<AuthRepository>()),
    )
    ..registerLazySingleton<RestoreSession>(
      () => RestoreSession(sl<AuthRepository>()),
    )
    ..registerFactory<AuthCubit>(
      () => AuthCubit(
        loginMerchant: sl<LoginMerchant>(),
        logoutMerchant: sl<LogoutMerchant>(),
        restoreSession: sl<RestoreSession>(),
      ),
    )
    ..registerLazySingleton<OrdersRemoteDataSource>(
      () => OrdersRemoteDataSourceImpl(sl<Dio>()),
    )
    ..registerLazySingleton<OrdersRepository>(
      () => OrdersRepositoryImpl(sl<OrdersRemoteDataSource>()),
    )
    ..registerLazySingleton<GetOrderDetails>(
      () => GetOrderDetails(sl<OrdersRepository>()),
    )
    ..registerLazySingleton<UpdateOrderStatus>(
      () => UpdateOrderStatus(sl<OrdersRepository>()),
    )
    ..registerFactory<OrderDetailsCubit>(
      () => OrderDetailsCubit(
        getOrderDetails: sl<GetOrderDetails>(),
        updateOrderStatus: sl<UpdateOrderStatus>(),
      ),
    );
}

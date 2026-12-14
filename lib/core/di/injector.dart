import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../data/datasources/product_remote_data_sources.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/repositories/product_repository.dart';
import '../network/api_client.dart';

final getIt = GetIt.instance;

/// Register in layer order: core, data sources, repositories, use cases, BLoCs.
void setupDependencies() {
  getIt
    ..registerLazySingleton<Dio>(createDio)
    ..registerLazySingleton<ProductRemoteDataSources>(() => ProductRemoteDataSources(getIt()))
    ..registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(getIt()));
}

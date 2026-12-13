import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../network/api_client.dart';

final getIt = GetIt.instance;

/// Register in layer order: core, data sources, repositories, use cases, BLoCs.
void setupDependencies() {
  getIt.registerLazySingleton<Dio>(createDio);
}

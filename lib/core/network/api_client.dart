import 'package:dio/dio.dart';

const _baseUrl = String.fromEnvironment('BASE_URL');

Dio createDio() => Dio(
  BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ),
);

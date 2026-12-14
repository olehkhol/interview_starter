import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:interview_starter/core/error/failure.dart';
import 'package:interview_starter/data/datasources/product_remote_data_sources.dart';
import 'package:interview_starter/domain/entities/product.dart';
import 'package:interview_starter/domain/entities/product_page.dart';
import 'package:interview_starter/domain/repositories/product_repository.dart';

class ProductRepositoryImpl(final ProductRemoteDataSources _remote) implements ProductRepository {
  @override
  Future<ProductPage> search({required String query, required int skip, required int limit}) =>
      _guard(() async {
        final page = await _remote.search(query: query, skip: skip, limit: limit);
        return page.toEntity();
      });

  @override
  Future<Product> fetchById(int id) => _guard(() async {
    final product = await _remote.fetchById(id);
    return product.toEntity();
  });

  /// Turns every data layer error into a [Failure], keeping the original stack trace.
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error, stackTrace) {
      _fail(_failureOf(error), error, stackTrace);
    } catch (error, stackTrace) {
      // A body of an unexpected shape makes fromJson throw a TypeError.
      _fail(const ServerFailure(), error, stackTrace);
    }
  }

  Failure _failureOf(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => const NetworkFailure(),
    _ => const ServerFailure(),
  };

  Never _fail(Failure failure, Object error, StackTrace stackTrace) {
    log('$failure', name: 'ProductRepository', error: error, stackTrace: stackTrace);
    Error.throwWithStackTrace(failure, stackTrace);
  }
}

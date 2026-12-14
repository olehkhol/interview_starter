import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:interview_starter/core/error/failure.dart';
import 'package:interview_starter/data/datasources/product_remote_data_sources.dart';
import 'package:interview_starter/data/models/data_model.dart';
import 'package:interview_starter/domain/entities/product.dart';
import 'package:interview_starter/domain/entities/product_page.dart';
import 'package:interview_starter/domain/repositories/product_repository.dart';

class ProductRepositoryImpl(final ProductRemoteDataSources _remote) implements ProductRepository {
  @override
  Future<ProductPage> search({required String query, required int skip, required int limit}) =>
      _guard(() => _remote.search(query: query, skip: skip, limit: limit));

  @override
  Future<Product> fetchById(int id) => _guard(() => _remote.fetchById(id));

  Future<E> _guard<E>(Future<DataModel<E>> Function() request) async {
    try {
      final model = await request();
      return model.toEntity();
    } on DioException catch (error, stackTrace) {
      _fail(_failureOf(error), error, stackTrace);
    } catch (error, stackTrace) {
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

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interview_starter/core/error/failure.dart';
import 'package:interview_starter/data/datasources/product_remote_data_sources.dart';
import 'package:interview_starter/data/models/product_model.dart';
import 'package:interview_starter/data/models/product_page_model.dart';
import 'package:interview_starter/data/repositories/product_repository_impl.dart';
import 'package:interview_starter/domain/entities/product.dart';
import 'package:interview_starter/domain/entities/product_page.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements ProductRemoteDataSources {}

const model = ProductModel(id: 1, title: 'Phone', description: 'New', price: 10, thumbnail: 't');
const entity = Product(id: 1, title: 'Phone', description: 'New', price: 10, thumbnail: 't');

void main() {
  late MockRemote remote;
  late ProductRepositoryImpl repository;

  setUp(() {
    remote = MockRemote();
    repository = ProductRepositoryImpl(remote);
  });

  test('search passes the arguments once and maps the page', () async {
    when(
      () => remote.search(query: 'phone', skip: 0, limit: 20),
    ).thenAnswer((_) async => const ProductPageModel(products: [model], total: 1));

    final page = await repository.search(query: 'phone', skip: 0, limit: 20);

    expect(page, const ProductPage(items: [entity], total: 1));
    verify(() => remote.search(query: 'phone', skip: 0, limit: 20)).called(1);
  });

  test('fetchById maps the product', () async {
    when(() => remote.fetchById(1)).thenAnswer((_) async => model);

    expect(await repository.fetchById(1), entity);
  });

  DioException dioError(DioExceptionType type) =>
      DioException(requestOptions: RequestOptions(), type: type);

  for (final type in [
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  ]) {
    test('${type.name} becomes NetworkFailure', () {
      when(() => remote.fetchById(1)).thenAnswer((_) async => throw dioError(type));

      expect(repository.fetchById(1), throwsA(isA<NetworkFailure>()));
    });
  }

  test('a bad status code becomes ServerFailure', () {
    when(
      () => remote.fetchById(1),
    ).thenAnswer((_) async => throw dioError(DioExceptionType.badResponse));

    expect(repository.fetchById(1), throwsA(isA<ServerFailure>()));
  });

  test('a body of an unexpected shape becomes ServerFailure', () {
    when(
      () => remote.fetchById(1),
    ).thenAnswer((_) async => ProductModel.fromJson(const {'id': 'not a number'}));

    expect(repository.fetchById(1), throwsA(isA<ServerFailure>()));
  });
}

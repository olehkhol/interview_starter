import 'package:dio/dio.dart';
import 'package:interview_starter/data/models/product_model.dart';
import 'package:interview_starter/data/models/product_page_model.dart';

class ProductRemoteDataSources(final Dio _dio) {
  Future<ProductPageModel> search({
    required String query,
    required int skip,
    required int limit,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/products/search',
      queryParameters: {'q': query, 'skip': skip, 'limit': limit},
    );

    return ProductPageModel.fromJson(response.data!);
  }

  Future<ProductModel> fetchById(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/products/$id');

    return ProductModel.fromJson(response.data!);
  }
}

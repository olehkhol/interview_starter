import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interview_starter/data/datasources/product_remote_data_sources.dart';

void main() {
  test('fetchById builds a valid URL when the base URL has no trailing slash', () async {
    Uri? requested;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requested = options.uri;
            handler.resolve(
              Response(
                requestOptions: options,
                data: <String, dynamic>{
                  'id': 1,
                  'title': 'Phone',
                  'description': 'New',
                  'price': 10,
                  'thumbnail': 't',
                },
              ),
            );
          },
        ),
      );

    await ProductRemoteDataSources(dio).fetchById(1);

    expect(requested, Uri.parse('https://example.com/products/1'));
  });
}

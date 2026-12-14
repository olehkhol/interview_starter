import 'package:interview_starter/domain/entities/product.dart';
import 'package:interview_starter/domain/entities/product_page.dart';

abstract interface class ProductRepository {
  Future<ProductPage> search({required String query, required int skip, required int limit});

  Future<Product> fetchById(int id);
}

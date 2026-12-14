import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:interview_starter/domain/entities/product.dart';

part 'product_page.freezed.dart';

@freezed
abstract class ProductPage with _$ProductPage {
  const factory ProductPage({required List<Product> items, required int total}) = _ProductPage;
}

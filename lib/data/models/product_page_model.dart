import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:interview_starter/data/models/data_model.dart';
import 'package:interview_starter/data/models/product_model.dart';
import 'package:interview_starter/domain/entities/product_page.dart';

part 'product_page_model.freezed.dart';
part 'product_page_model.g.dart';

@freezed
abstract class ProductPageModel with _$ProductPageModel implements DataModel<ProductPage> {
  const ProductPageModel._();

  const factory ProductPageModel({required List<ProductModel> products, required int total}) =
      _ProductPageModel;

  factory ProductPageModel.fromJson(Map<String, dynamic> json) => _$ProductPageModelFromJson(json);

  @override
  ProductPage toEntity() =>
      ProductPage(items: products.map((p) => p.toEntity()).toList(), total: total);
}

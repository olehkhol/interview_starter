import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:interview_starter/data/models/data_model.dart';
import 'package:interview_starter/domain/entities/product.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

@freezed
abstract class ProductModel with _$ProductModel implements DataModel<Product> {
  const ProductModel._();

  const factory ProductModel({
    required int id,
    required String title,
    required String description,
    required double price,
    required String thumbnail,
  }) = _ProductModel;

  factory ProductModel.fromJson(Map<String, dynamic> json) => _$ProductModelFromJson(json);

  @override
  Product toEntity() =>
      Product(id: id, title: title, description: description, price: price, thumbnail: thumbnail);
}

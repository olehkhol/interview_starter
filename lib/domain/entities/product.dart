import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';

@freezed
class const Product({
  required final int id,
  required final String title,
  required final String description,
  required final double price,
  required final String thumbnail,
}) with _$Product;

// import 'package:posapp/models/product.dart';
//
// class CartItem {
//   final Product product;
//   final String uniqueLineId;
//   CartItem({required this.product, required this.uniqueLineId});
// }


import 'product.dart';

class CartItem {
  final Product product;
  final String uniqueLineId;

  CartItem({
    required this.product,
    required this.uniqueLineId,
  });

  Map<String, dynamic> toMap() {
    return {
      'product': product.toMap(),
      'uniqueLineId': uniqueLineId,
    };
  }

  factory CartItem.fromMap(Map map) {
    return CartItem(
      product: Product.fromMap(map['product']),
      uniqueLineId: map['uniqueLineId'],
    );
  }
}


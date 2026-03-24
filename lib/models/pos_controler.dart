import 'package:posapp/models/product.dart';

import 'cart_item.dart';

class PosController {
  static final PosController instance = PosController._();
  PosController._();

  List<CartItem> currentOrder = [];

  void add(Product p) {
    currentOrder.add(
      CartItem(
        product: p,
        uniqueLineId: DateTime.now().toString(),
      ),
    );
  }

  void removeOne(String code) {
    int idx = currentOrder.indexWhere((e) => e.product.code == code);
    if (idx != -1) currentOrder.removeAt(idx);
  }

  int getCount(String code) {
    return currentOrder.where((e) => e.product.code == code).length;
  }

  double get subtotal {
    return currentOrder.fold(
      0.0,
          (sum, e) => sum + e.product.price,
    );
  }

  void clear() {
    currentOrder.clear();
  }
}
// import 'package:hive_flutter/hive_flutter.dart';
// import '../models/product.dart';
//
// class HiveService {
//   static const String productBox = "products";
//
//   static Future init() async {
//     await Hive.initFlutter();
//     await Hive.openBox(productBox);
//   }
//
//   static List<Product> getProducts() {
//     final box = Hive.box(productBox);
//     return box.values
//         .map((e) => Product.fromMap(Map<String, dynamic>.from(e)))
//         .toList();
//   }
//
//   static addProduct(Product p) {
//     // Hive.box(productBox).put(p.id, p.toMap());
//     Hive.box(productBox).put(p.code, p.toMap());
//   }
// }



import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';

class HiveService {
  static const String productBox = "inventoryBox";
  static const String authBox = "authBox";
  static const String ordersBox = "ordersBox";

  static Future init() async {
    await Hive.initFlutter();
    await Hive.openBox(productBox);
    await Hive.openBox(authBox);
    await Hive.openBox(ordersBox);
  }

  // --- PRODUCT LOGIC ---
  static List<Product> getProducts() {
    final box = Hive.box(productBox);
    return box.values
        .map((e) => Product.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  static addProduct(Product p) {
    Hive.box(productBox).put(p.code, p.toMap());
  }

  // --- AUTH LOGIC (FOR LOGOUT) ---

  // Call this when user registers or logins
  static void setLoggedIn(bool status) {
    Hive.box(authBox).put('isLoggedIn', status);
  }

  // Check this in main.dart
  static bool isLoggedIn() {
    return Hive.box(authBox).get('isLoggedIn', defaultValue: false);
  }

  static String? getStaffName() {
    return Hive.box(authBox).get('staffName');
  }
}

//
// class Product {
//   final String code;
//   final String name;
//   final String category;
//   final String unit;
//   final double price;
//
//   Product({
//     required this.code,
//     required this.name,
//     required this.category,
//     required this.unit,
//     required this.price,
//   });
//
//   Map<String, dynamic> toMap() => {
//     'code': code,
//     'name': name,
//     'category': category,
//     'unit': unit,
//     'price': price,
//   };
//
//   factory Product.fromMap(Map map) => Product(
//     code: map['code'].toString(),
//     name: map['name'] ?? '',
//     category: map['category'] ?? 'General',
//     unit: map['unit'] ?? 'Pc',
//     price: (map['price'] ?? 0).toDouble(),
//   );
// }



import 'dart:typed_data';

class Product {
  final String code;
  final String name;
  final String category;
  final String unit;
  final double price;
  final int stock;

  final Uint8List? imageBytes; // Change imagePath to imageBytes for Web

  Product({
    required this.code,
    required this.name,
    required this.category,
    required this.unit,
    required this.price,
    this.imageBytes,
    required this.stock,

  });

  Map<String, dynamic> toMap() => {
    'code': code,
    'name': name,
    'category': category,
    'unit': unit,
    'price': price,
    'imageBytes': imageBytes,
    "stock": stock,

  };

  factory Product.fromMap(Map map) => Product(
    code: map['code'].toString(),
    name: map['name'] ?? '',
    stock: map["stock"] ?? 0,

    category: map['category'] ?? 'General',
    unit: map['unit'] ?? 'Pc',
    price: (map['price'] ?? 0).toDouble(),
    imageBytes: map['imageBytes'] as Uint8List?,
  );
}
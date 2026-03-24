// import 'dart:typed_data';
// import 'package:image_picker/image_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'dart:async';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
// import '../../widgets/FloatingMenu.dart';
// import '../cart_item.dart';
// import '../product.dart';
// import 'Hold_Orders_screen.dart';
//
// class PosDashboard extends StatefulWidget {
//   final VoidCallback onThemeChanged;
//
//   const PosDashboard({super.key, required this.onThemeChanged});
//   @override
//   State<PosDashboard> createState() => _PosDashboardState();
// }
//
// class _PosDashboardState extends State<PosDashboard> {
//   final holdBox = Hive.box('holdOrdersBox');
//
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   final productBox = Hive.box('inventoryBox');
//   final ordersBox = Hive.box('ordersBox');
//
//   bool _isProductInCurrentOrder(Product product) {
//     return orderItems.any((item) => item.product.code == product.code);
//   }
//
//   // Uint8List? pickedImage;
//   final picker = ImagePicker();
//
//   List<Product> allProducts = [];
//   List<CartItem> orderItems = [];
//   List<String> categories = ["All"];
//   String selectedCategory = "All";
//   String searchQuery = "";
//   late String _timeString;
//   late Timer _timer;
//
//   String selectedPaymentMode = "CASH";
//
//   String generateInvoiceNumber() {
//     final box = Hive.box('invoiceBox');
//
//     int last = box.get('lastInvoice', defaultValue: 0);
//     int next = last + 1;
//
//     box.put('lastInvoice', next);
//
//     return "INV-${next.toString().padLeft(6, '0')}";
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _loadProducts();
//     _timeString = DateFormat(
//       'EEEE, MMM d, yyyy | hh:mm:ss a',
//     ).format(DateTime.now());
//     _timer = Timer.periodic(const Duration(seconds: 1), (t) {
//       if (!mounted) return;
//       setState(() {
//         _timeString = DateFormat(
//           'EEEE, MMM d, yyyy | hh:mm:ss a',
//         ).format(DateTime.now());
//       });
//     });
//
//     // _timer = Timer.periodic(
//     //   const Duration(seconds: 1),
//     //   (t) => setState(
//     //     () => _timeString = DateFormat(
//     //       'EEEE, MMM d, yyyy | hh:mm:ss a',
//     //     ).format(DateTime.now()),
//     //   ),
//     // );
//   }
//
//   @override
//   void dispose() {
//     _timer.cancel();
//     super.dispose();
//   }
//
//   Future<void> pickImage(
//     StateSetter setDialogState,
//     void Function(Uint8List bytes) onPicked,
//   ) async {
//     final XFile? file = await picker.pickImage(
//       source: ImageSource.gallery,
//       imageQuality: 70,
//     );
//
//     if (file != null) {
//       final bytes = await file.readAsBytes();
//       setDialogState(() {
//         onPicked(bytes);
//       });
//     }
//   }
//
//   Future<void> _openHoldOrdersScreen() async {
//     final data = await Navigator.push(
//       context,
//       MaterialPageRoute(builder: (_) => HoldOrdersScreen()),
//     );
//
//     if (!mounted || data == null) return;
//
//     final List items = data["items"];
//
//     List<CartItem> restored = [];
//
//     for (var e in items) {
//       for (int i = 0; i < e["qty"]; i++) {
//         restored.add(
//           CartItem(
//             product: Product(
//               code: e["code"],
//               name: e["name"],
//               price: e["price"],
//               category: "",
//               unit: "Pc",
//             ),
//             uniqueLineId: DateTime.now().millisecondsSinceEpoch.toString(),
//           ),
//         );
//       }
//     }
//
//     setState(() {
//       orderItems = restored;
//       selectedPaymentMode = data["paymentMode"];
//     });
//
//     holdBox.delete(data["holdId"]);
//   }
//
//   // Future<void> _openHoldOrdersScreen() async {
//   //   final data = await Navigator.push(
//   //     context,
//   //     MaterialPageRoute(builder: (_) => HoldOrdersScreen()),
//   //   );
//   //
//   //   if (!mounted) return; // ✅ prevents crash
//   //   if (data == null) return;
//   //
//   //   if (data != null) {
//   //     final List list = data["items"];
//   //
//   //     setState(() {
//   //       orderItems = list.map((e) => CartItem.fromMap(e)).toList();
//   //       selectedPaymentMode = data["paymentMode"];
//   //     });
//   //
//   //     Hive.box('holdOrdersBox').delete(data["holdId"]);
//   //   }
//   // }
//
//   // Future<void> pickImage(StateSetter setDialogState) async {
//   //   final XFile? file = await picker.pickImage(
//   //     source: ImageSource.gallery,
//   //     imageQuality: 70,
//   //   );
//   //
//   //   if (file != null) {
//   //     final bytes = await file.readAsBytes();
//   //     setDialogState(() {
//   //       pickedImage = bytes;
//   //     });
//   //   }
//   // }
//
//   void _loadProducts() {
//     final stored = productBox.values.toList();
//     setState(() {
//       allProducts = stored.map((m) => Product.fromMap(m as Map)).toList();
//       categories = ["All"];
//       for (var p in allProducts) {
//         if (!categories.contains(p.category)) categories.add(p.category);
//       }
//     });
//   }
//
//   void _saveHoldOrder(String customerName) {
//     if (orderItems.isEmpty) return;
//
//     // -------- GROUP ITEMS FIRST ----------
//     Map<String, List<CartItem>> grouped = {};
//
//     for (var item in orderItems) {
//       grouped.putIfAbsent(item.product.code, () => []).add(item);
//     }
//
//     // -------- TOTALS ----------
//     double subtotal = orderItems.fold(0, (sum, e) => sum + e.product.price);
//
//     double cgst = subtotal * 0.025;
//     double sgst = subtotal * 0.025;
//     double total = subtotal + cgst + sgst;
//
//     final holdId = "HOLD-${DateTime.now().millisecondsSinceEpoch}";
//
//     // -------- SAVE ----------
//     holdBox.put(holdId, {
//       "holdId": holdId,
//       "customer": customerName,
//       "time": DateFormat('hh:mm a').format(DateTime.now()),
//       "paymentMode": selectedPaymentMode,
//
//       "subtotal": subtotal,
//       "cgst": cgst,
//       "sgst": sgst,
//       "total": total,
//
//       // ✅ ONE ENTRY PER PRODUCT
//       "items": grouped.entries.map((e) {
//         final p = e.value.first.product;
//
//         return {
//           "code": p.code,
//           "name": p.name,
//           "price": p.price,
//           "qty": e.value.length,
//         };
//       }).toList(),
//     });
//
//     setState(() {
//       orderItems.clear();
//       selectedPaymentMode = "CASH";
//     });
//
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(const SnackBar(content: Text("Order Held Successfully")));
//   }
//
//   void _holdOrderWithCustomerDialog() {
//     final nameCtrl = TextEditingController();
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Hold Order"),
//         content: TextField(
//           controller: nameCtrl,
//           decoration: const InputDecoration(
//             labelText: "Customer Name / Table No / Token",
//             border: OutlineInputBorder(),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("CANCEL"),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             onPressed: () {
//               if (nameCtrl.text.trim().isEmpty) return;
//
//               _saveHoldOrder(nameCtrl.text.trim());
//               Navigator.pop(context);
//             },
//             child: const Text("HOLD"),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // void _restoreHeldOrder(Map data) {
//   //   final List list = data["items"];
//   //
//   //   setState(() {
//   //     orderItems = list.map((e) => CartItem.fromMap(e)).toList();
//   //     selectedPaymentMode = data["paymentMode"];
//   //   });
//   // }
//
//   // void _showHoldOrders() {
//   //   showDialog(
//   //     context: context,
//   //     builder: (_) => AlertDialog(
//   //       title: const Text("Held Orders"),
//   //       content: SizedBox(
//   //         width: 400,
//   //         child: ValueListenableBuilder(
//   //           valueListenable: holdBox.listenable(),
//   //           builder: (c, Box box, _) {
//   //             if (box.isEmpty) {
//   //               return const Text("No held orders");
//   //             }
//   //
//   //             return ListView(
//   //               shrinkWrap: true,
//   //               children: box.values.map((e) {
//   //                 return ListTile(
//   //                   title: Text(e["customer"] ?? "No Name"),
//   //                   subtitle: Text("${e["holdId"]} • ${e["time"] ?? ""}"),
//   //
//   //                   trailing: const Icon(Icons.restore),
//   //                   onTap: () {
//   //                     _restoreHeldOrder(e);
//   //                     holdBox.delete(e["holdId"]);
//   //                     Navigator.pop(context);
//   //                   },
//   //                 );
//   //               }).toList(),
//   //             );
//   //           },
//   //         ),
//   //       ),
//   //     ),
//   //   );
//   // }
//
//   void _completeOrder(
//     double total,
//     double cgst,
//     double sgst,
//     double subtotal,
//   ) async {
//     if (orderItems.isEmpty) return;
//
//     // 1. Group items
//     Map<String, List<CartItem>> grouped = {};
//     for (var item in orderItems) {
//       grouped.putIfAbsent(item.product.code, () => []).add(item);
//     }
//
//     // ✅ GENERATE FIRST
//     final invoiceNo = generateInvoiceNumber();
//
//     // ✅ THEN PRINT
//     await _printReceipt(invoiceNo, total, cgst, sgst, subtotal, grouped);
//
//     // 3. Save order
//     List<String> formattedItems = grouped.entries
//         .map((e) => "${e.value.first.product.name} x ${e.value.length}")
//         .toList();
//
//     final orderData = {
//       'orderId': invoiceNo,
//       'dateTime': DateTime.now().toIso8601String(),
//
//       'subtotal': subtotal,
//       'cgst': cgst,
//       'sgst': sgst,
//       'total': total,
//
//       'paymentMode': selectedPaymentMode, // CASH / CARD / UPI
//       'status': 'COMPLETED', // COMPLETED | HOLD | CANCELLED
//       // 'syncStatus': 'LOCAL',               // for future sync
//       'syncStatus': 'PENDING',
//
//       'staff': Hive.box('authBox').get('staffName'),
//
//       'items': grouped.entries.map((e) {
//         final p = e.value.first.product;
//         return {
//           'code': p.code,
//           'name': p.name,
//           'price': p.price,
//           'qty': e.value.length,
//           'amount': p.price * e.value.length,
//         };
//       }).toList(),
//     };
//
//     // final orderData = {
//     //   'orderId': invoiceNo,
//     //   'dateTime': DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
//     //   'subtotal': subtotal,
//     //   'cgst': cgst,
//     //   'sgst': sgst,
//     //   'total': total,
//     //   'items': formattedItems,
//     //   'staff': Hive.box('authBox').get('staffName') ?? 'User',
//     //   'paymentMode': selectedPaymentMode,
//     //   'status': 'COMPLETED',
//     // };
//
//     await ordersBox.add(orderData);
//
//     setState(() {
//       orderItems.clear();
//       selectedPaymentMode = "CASH";
//     });
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text("Receipt Generated & Order Saved!"),
//         backgroundColor: Colors.green,
//       ),
//     );
//     print("ORDER SYNC STATUS: ${orderData['syncStatus']}");
//   }
//
//   Future<void> _printReceipt(
//     String invoiceNo,
//     double total,
//     double cgst,
//     double sgst,
//     double subtotal,
//     Map<String, List<CartItem>> grouped,
//   ) async {
//     final pdf = pw.Document();
//
//     final authBox = Hive.box('authBox');
//
//     // FETCH DYNAMIC DATA
//     final vendor =
//         authBox.get('vendorName')?.toString().toUpperCase() ?? "ZENIC POINT";
//     final address = authBox.get('address') ?? "ADDRESS NOT SET";
//     final tin = authBox.get('tin') ?? "";
//     final taxNo = authBox.get('taxNo') ?? "";
//
//     // final vendorName = Hive.box('authBox').get('vendorName') ?? "VIKI HOTEL";
//
//     pdf.addPage(
//       pw.Page(
//         pageFormat: PdfPageFormat.roll80,
//         build: (pw.Context context) {
//           return pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               // --- HEADER SECTION ---
//               pw.Center(
//                 child: pw.Column(
//                   children: [
//                     pw.Text(
//                       vendor.toUpperCase(),
//                       style: pw.TextStyle(
//                         fontSize: 14,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                     pw.Text(
//                       address.toUpperCase(),
//                       style: const pw.TextStyle(fontSize: 8),
//                     ), // DYNAMIC                  pw.Text("TELANGANA", style: const pw.TextStyle(fontSize: 8)),
//                     pw.Text(
//                       "CASH/BILL",
//                       style: pw.TextStyle(
//                         fontSize: 9,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               pw.SizedBox(height: 5),
//
//               // --- DATE AND TIME LINES ---
//               pw.Text(
//                 "Bill No : $invoiceNo",
//                 style: const pw.TextStyle(fontSize: 8),
//               ),
//               pw.Text(
//                 "Date : ${DateFormat('dd/MM/yyyy').format(DateTime.now())}",
//                 style: const pw.TextStyle(fontSize: 8),
//               ),
//               pw.Text(
//                 "Time : ${DateFormat('hh:mm a').format(DateTime.now())}",
//                 style: const pw.TextStyle(fontSize: 8),
//               ),
//               // pw.Text("Pos No : 1", style: const pw.TextStyle(fontSize: 8)),
//               pw.Text(
//                 "Billed by : ${Hive.box('authBox').get('staffName') ?? 'CASH1'}",
//                 style: const pw.TextStyle(fontSize: 8),
//               ),
//
//               pw.Text("-" * 50, style: const pw.TextStyle(fontSize: 8)),
//
//               // --- TABLE HEADER ---
//               pw.Row(
//                 children: [
//                   pw.Expanded(
//                     flex: 3,
//                     child: pw.Text(
//                       "Item",
//                       style: pw.TextStyle(
//                         fontSize: 8,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   pw.Expanded(
//                     child: pw.Text(
//                       "Qty",
//                       style: pw.TextStyle(
//                         fontSize: 8,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   pw.Expanded(
//                     child: pw.Text(
//                       "Price",
//                       style: pw.TextStyle(
//                         fontSize: 8,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   pw.Expanded(
//                     child: pw.Text(
//                       "Amount",
//                       style: pw.TextStyle(
//                         fontSize: 8,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                       textAlign: pw.TextAlign.right,
//                     ),
//                   ),
//                 ],
//               ),
//               pw.Text("-" * 50, style: const pw.TextStyle(fontSize: 8)),
//
//               // --- ITEMS ---
//               ...grouped.entries.map((e) {
//                 final p = e.value.first.product;
//                 int qty = e.value.length;
//                 return pw.Padding(
//                   padding: const pw.EdgeInsets.symmetric(vertical: 1),
//                   child: pw.Row(
//                     children: [
//                       pw.Expanded(
//                         flex: 3,
//                         child: pw.Text(
//                           p.name.toUpperCase(),
//                           style: const pw.TextStyle(fontSize: 8),
//                         ),
//                       ),
//                       pw.Expanded(
//                         child: pw.Text(
//                           qty.toString(),
//                           style: const pw.TextStyle(fontSize: 8),
//                         ),
//                       ),
//                       pw.Expanded(
//                         child: pw.Text(
//                           p.price.toStringAsFixed(2),
//                           style: const pw.TextStyle(fontSize: 8),
//                         ),
//                       ),
//                       pw.Expanded(
//                         child: pw.Text(
//                           (p.price * qty).toStringAsFixed(2),
//                           style: const pw.TextStyle(fontSize: 8),
//                           textAlign: pw.TextAlign.right,
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//
//               pw.Text("-" * 50, style: const pw.TextStyle(fontSize: 8)),
//
//               pw.Text(
//                 "Items : ${grouped.length}",
//                 style: const pw.TextStyle(fontSize: 8),
//               ),
//
//               pw.Text(
//                 "Payment : $selectedPaymentMode",
//                 style: const pw.TextStyle(fontSize: 8),
//               ),
//
//               // --- TOTALS SECTION ---
//               _cashBillRow("SubTotal", subtotal.toStringAsFixed(2)),
//               _cashBillRow("CGST (2.5%)", cgst.toStringAsFixed(2)),
//               _cashBillRow("SGST (2.5%)", sgst.toStringAsFixed(2)),
//               pw.Text("-" * 50, style: const pw.TextStyle(fontSize: 8)),
//
//               pw.Row(
//                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                 children: [
//                   pw.Text(
//                     "Total (Incl. TAX) : INR",
//                     style: pw.TextStyle(
//                       fontSize: 9,
//                       fontWeight: pw.FontWeight.bold,
//                     ),
//                   ),
//                   pw.Text(
//                     total.toStringAsFixed(2),
//                     style: pw.TextStyle(
//                       fontSize: 9,
//                       fontWeight: pw.FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//               pw.Text("-" * 50, style: const pw.TextStyle(fontSize: 8)),
//
//               // --- FOOTER ---
//               pw.SizedBox(height: 5),
//               pw.Center(
//                 child: pw.Text(
//                   "Thank you!! Visit Again!!!",
//                   style: const pw.TextStyle(fontSize: 8),
//                 ),
//               ),
//               if (tin.isNotEmpty)
//                 pw.Center(
//                   child: pw.Text(
//                     "TIN : $tin",
//                     style: const pw.TextStyle(fontSize: 7),
//                   ),
//                 ),
//               if (taxNo.isNotEmpty)
//                 pw.Center(
//                   child: pw.Text(
//                     "S.Tax No : $taxNo",
//                     style: const pw.TextStyle(fontSize: 7),
//                   ),
//                 ),
//             ],
//           );
//         },
//       ),
//     );
//
//     await Printing.layoutPdf(
//       onLayout: (PdfPageFormat format) async => pdf.save(),
//       name: 'Cash_Bill_${DateTime.now().millisecondsSinceEpoch}',
//     );
//   }
//
//   // Helper for right-aligned total rows
//   pw.Widget _cashBillRow(String label, String value) {
//     return pw.Row(
//       children: [
//         pw.Expanded(
//           flex: 3,
//           child: pw.Text(label, style: const pw.TextStyle(fontSize: 8)),
//         ),
//         pw.Expanded(
//           child: pw.Text(":", style: const pw.TextStyle(fontSize: 8)),
//         ),
//         pw.Expanded(
//           child: pw.Text(
//             value,
//             style: const pw.TextStyle(fontSize: 8),
//             textAlign: pw.TextAlign.right,
//           ),
//         ),
//       ],
//     );
//   }
//
//   pw.Widget _receiptRow(String label, String value) {
//     return pw.Padding(
//       padding: const pw.EdgeInsets.symmetric(vertical: 2),
//       child: pw.Row(
//         mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//         children: [pw.Text(label), pw.Text(value)],
//       ),
//     );
//   }
//
//   void _confirmDeleteProduct(Product product) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Delete Item"),
//         content: Text(
//           "Are you sure you want to delete '${product.name}'?\nThis action cannot be undone.",
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("CANCEL"),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             onPressed: () {
//               productBox.delete(product.code);
//               _loadProducts();
//               Navigator.pop(context); // close confirm dialog
//               Navigator.pop(context); // close edit dialog
//             },
//             child: const Text("DELETE"),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _addOrUpdateProduct(Product p, {Product? existing}) {
//     final newCode = p.code.trim();
//
//     // If editing and code changed
//     if (existing != null && existing.code != newCode) {
//       if (productBox.containsKey(newCode)) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Item Code already exists")),
//         );
//         return;
//       }
//       productBox.delete(existing.code);
//     }
//
//     // If adding new
//     if (existing == null && productBox.containsKey(newCode)) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Item Code already exists")));
//       return;
//     }
//
//     productBox.put(newCode, p.toMap());
//     _loadProducts();
//   }
//
//   // void _addNewProduct(Product p) {
//   //   productBox.put(p.code, p.toMap());
//   //   _loadProducts();
//   // }
//
//   @override
//   Widget build(BuildContext context) {
//     double screenWidth = MediaQuery.of(context).size.width;
//     bool isMobile = screenWidth < 800;
//
//     final filtered = allProducts.where((p) {
//       final matchesSearch = p.name.toLowerCase().contains(
//         searchQuery.toLowerCase(),
//       );
//       final matchesCat =
//           selectedCategory == "All" || p.category == selectedCategory;
//       return matchesSearch && matchesCat;
//     }).toList();
//
//     double subtotal = orderItems.fold(
//       0.0,
//       (sum, item) => sum + item.product.price,
//     );
//     double cgst = subtotal * 0.025; // Fixed 2.5%
//     double sgst = subtotal * 0.025; // Fixed 2.5%
//     double finalTotal = subtotal + cgst + sgst;
//
//     return Scaffold(
//       key: _scaffoldKey,
//       drawer: FloatingMenu(
//         staffName: Hive.box('authBox').get('staffName'),
//         onAddItem: () => _showAddEditItemDialog(context),
//         onThemeChanged: widget.onThemeChanged,
//         onShowHoldOrders: _openHoldOrdersScreen,
//       ),
//       body: Column(
//         children: [
//           // Container(
//           //   height: 75,
//           //   decoration: const BoxDecoration(
//           //     gradient: LinearGradient(
//           //       colors: [
//           //         Color(0xFF2BC6D4),
//           //         Color(0xFF2789D4),
//           //         Color(0xFF1D4ED4),
//           //       ],
//           //       begin: Alignment.centerLeft,
//           //       end: Alignment.centerRight,
//           //     ),
//           //     border: Border(
//           //       bottom: BorderSide(color: Colors.white10, width: 0.5),
//           //     ),
//           //   ),
//           //   padding: const EdgeInsets.symmetric(horizontal: 20),
//           //   child: Row(
//           //     children: [
//           //       IconButton(
//           //         icon: const Icon(
//           //           Icons.menu_open,
//           //           color: Colors.white, // Bright Cyan-Blue for visibility                    size: 30,
//           //         ),
//           //         onPressed: () => _scaffoldKey.currentState?.openDrawer(),
//           //       ),
//           //       const SizedBox(width: 15),
//           //       Column(
//           //         mainAxisAlignment: MainAxisAlignment.center,
//           //         crossAxisAlignment: CrossAxisAlignment.start,
//           //         children: [
//           //           Text(
//           //             Hive.box('authBox').get('vendorName')?.toString().toUpperCase() ?? "SHASI LUNCH HOME",
//           //             style: const TextStyle(
//           //               color: Colors.white,
//           //               fontWeight: FontWeight.bold,
//           //               fontSize: 18,
//           //               letterSpacing: 1.1,
//           //             ),
//           //           ),
//           //           Text(
//           //             "Operator: ${Hive.box('authBox').get('staffName') ?? 'User'} | $_timeString",
//           //             style: const TextStyle(
//           //               color: Color(0xFF8ED1E6), // The exact light blue from the image
//           //               fontSize: 11,
//           //             ),
//           //           ),
//           //         ],
//           //       ),
//           //       const Spacer(),
//           //       Container(
//           //         width: 320,
//           //         height: 40,
//           //         decoration: BoxDecoration(
//           //           color: const Color(0xFF1B1C1E), // Deeper charcoal
//           //           borderRadius: BorderRadius.circular(8),
//           //           border: Border.all(color: Colors.white.withOpacity(0.05)),
//           //         ),
//           //         child: TextField(
//           //           cursorColor: const Color(0xFF3EC7F5),
//           //           textAlignVertical: TextAlignVertical.center, // Better centering
//           //           onChanged: (v) => setState(() => searchQuery = v),
//           //           style: const TextStyle(color: Colors.white, fontSize: 14),
//           //           decoration: InputDecoration(
//           //             prefixIcon: const Icon(Icons.search, color: Color(0xFF3EC7F5), size: 20),
//           //             hintText: "Search menu...",
//           //             hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
//           //             border: InputBorder.none,
//           //             isDense: true, // Reduces internal padding
//           //           ),
//           //         ),
//           //       ),
//           //     ],
//           //   ),
//           // ),
//           Container(
//             height: 75,
//             color: Theme.of(context).colorScheme.primary,
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Row(
//               children: [
//                 IconButton(
//                   icon: Icon(
//                     Icons.menu_open,
//                     color: Theme.of(context).colorScheme.surface,
//                     size: 30,
//                   ),
//                   onPressed: () => _scaffoldKey.currentState?.openDrawer(),
//                 ),
//                 const SizedBox(width: 15),
//                 Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       // Fetch Vendor Name from Hive, default to 'POS SYSTEM' if not found
//                       Hive.box(
//                             'authBox',
//                           ).get('vendorName')?.toString().toUpperCase() ??
//                           "POS SYSTEM",
//                       style: TextStyle(
//                         color: Theme.of(context).colorScheme.surface,
//                         fontWeight: FontWeight.bold,
//                         fontSize: 20, // Increased size for the Store Name
//                         letterSpacing: 1.2,
//                       ),
//                     ),
//                     Text(
//                       "Operator: ${Hive.box('authBox').get('staffName') ?? 'User'} | $_timeString",
//                       style: TextStyle(
//                         color: Theme.of(
//                           context,
//                         ).colorScheme.onPrimary.withOpacity(0.7),
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const Spacer(),
//                 Container(
//                   width: 300,
//                   height: 42,
//                   decoration: BoxDecoration(
//                     color: Theme.of(
//                       context,
//                     ).colorScheme.onPrimary.withOpacity(0.15),
//                     borderRadius: BorderRadius.circular(25),
//                   ),
//                   child: TextField(
//                     onChanged: (v) => setState(() => searchQuery = v),
//                     style: TextStyle(
//                       color: Theme.of(context).colorScheme.surface,
//                     ),
//                     decoration: InputDecoration(
//                       prefixIcon: Icon(
//                         Icons.search,
//                         color: Theme.of(
//                           context,
//                         ).colorScheme.onPrimary.withOpacity(0.7),
//                       ),
//                       hintText: "Search menu...",
//                       hintStyle: TextStyle(
//                         color: Theme.of(
//                           context,
//                         ).colorScheme.onPrimary.withOpacity(0.7),
//                       ),
//                       border: InputBorder.none,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           Expanded(
//             child: Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     Theme.of(context).colorScheme.surface,
//                     Theme.of(context).colorScheme.surface.withOpacity(0.9),
//                   ],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     flex: 7,
//                     child: Column(
//                       children: [
//                         const SizedBox(height: 25),
//                         Container(
//                           padding: const EdgeInsets.all(4),
//                           decoration: BoxDecoration(
//                             color: Theme.of(context).colorScheme.surface,
//                             borderRadius: BorderRadius.circular(30),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Theme.of(
//                                   context,
//                                 ).colorScheme.primary.withOpacity(0.12),
//                                 blurRadius: 18,
//                                 offset: Offset(0, 6),
//                               ),
//                             ],
//                           ),
//
//                           child: SingleChildScrollView(
//                             scrollDirection: Axis.horizontal,
//                             child: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: categories.map((cat) {
//                                 bool isSel = selectedCategory == cat;
//                                 return GestureDetector(
//                                   onTap: () =>
//                                       setState(() => selectedCategory = cat),
//                                   child: AnimatedContainer(
//                                     duration: const Duration(milliseconds: 250),
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 40,
//                                       vertical: 12,
//                                     ),
//                                     decoration: BoxDecoration(
//                                       // color: isSel
//                                       //     ? const Color(0xFF5F8FC9)
//                                       //     : Colors.transparent,
//                                       color: isSel
//                                           ? Theme.of(
//                                               context,
//                                             ).colorScheme.primary
//                                           : Theme.of(
//                                               context,
//                                             ).colorScheme.surface,
//
//                                       borderRadius: BorderRadius.circular(25),
//                                     ),
//                                     child: Text(
//                                       cat,
//                                       style: TextStyle(
//                                         color: isSel
//                                             ? Theme.of(
//                                                 context,
//                                               ).colorScheme.onPrimary
//                                             : Theme.of(
//                                                 context,
//                                               ).colorScheme.onSurface,
//
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               }).toList(),
//                             ),
//                           ),
//                         ),
//
//                         Expanded(
//                           child: GridView.builder(
//                             padding: const EdgeInsets.all(30),
//                             gridDelegate:
//                                 const SliverGridDelegateWithFixedCrossAxisCount(
//                                   crossAxisCount: 3,
//                                   crossAxisSpacing: 25,
//                                   mainAxisSpacing: 25,
//                                   childAspectRatio:
//                                       0.85, // from your first design
//                                 ),
//                             itemCount: filtered.length,
//                             itemBuilder: (context, i) {
//                               final p = filtered[i];
//
//                               // cleaner counting
//                               int count = orderItems
//                                   .where((item) => item.product.code == p.code)
//                                   .length;
//
//                               return GestureDetector(
//                                 onLongPress: () => _showAddEditItemDialog(
//                                   context,
//                                   existing: p,
//                                 ),
//                                 onTap: () => setState(() {
//                                   orderItems.add(
//                                     CartItem(
//                                       product: p,
//                                       uniqueLineId: DateTime.now()
//                                           .millisecondsSinceEpoch
//                                           .toString(),
//                                     ),
//                                   );
//                                 }),
//                                 child: Container(
//                                   decoration: BoxDecoration(
//                                     color: Theme.of(
//                                       context,
//                                     ).colorScheme.surface,
//                                     borderRadius: BorderRadius.circular(25),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: Theme.of(
//                                           context,
//                                         ).colorScheme.primary.withOpacity(0.15),
//                                         blurRadius: 22,
//                                         offset: Offset(0, 8),
//                                       ),
//                                     ],
//                                   ),
//
//                                   child: Column(
//                                     children: [
//                                       /// IMAGE / ICON AREA
//                                       Expanded(
//                                         flex: 3,
//                                         child: Container(
//                                           width: double.infinity,
//                                           decoration: BoxDecoration(
//                                             color: Theme.of(
//                                               context,
//                                             ).colorScheme.surfaceVariant,
//                                             borderRadius: BorderRadius.vertical(
//                                               top: Radius.circular(25),
//                                             ),
//                                           ),
//                                           child: Stack(
//                                             alignment: Alignment.center,
//                                             children: [
//                                               if (p.imageBytes != null)
//                                                 ClipRRect(
//                                                   borderRadius:
//                                                       BorderRadius.only(
//                                                         topLeft:
//                                                             Radius.circular(15),
//                                                         topRight:
//                                                             Radius.circular(15),
//                                                       ),
//                                                   child: SizedBox.expand(
//                                                     child: Image.memory(
//                                                       p.imageBytes!,
//                                                       fit: BoxFit.cover,
//                                                     ),
//                                                   ),
//                                                 )
//                                               else
//                                                 Icon(
//                                                   Icons.fastfood,
//                                                   size: 50,
//                                                   color: Theme.of(context)
//                                                       .colorScheme
//                                                       .onSurface
//                                                       .withOpacity(0.4),
//                                                 ),
//
//                                               // Icon(
//                                               //   p.category.toLowerCase().contains("drink")
//                                               //       ? Icons.coffee_outlined
//                                               //       : Icons.lunch_dining_outlined,
//                                               //   size: 50,
//                                               //   color: const Color(0xFFCBD5E1),
//                                               // ),
//
//                                               /// BADGE
//                                               if (count > 0)
//                                                 Positioned(
//                                                   top: 12,
//                                                   right: 12,
//                                                   child: CircleAvatar(
//                                                     radius: 12,
//                                                     backgroundColor:
//                                                         Colors.redAccent,
//                                                     child: Text(
//                                                       "$count",
//                                                       style: TextStyle(
//                                                         color: Theme.of(
//                                                           context,
//                                                         ).colorScheme.surface,
//
//                                                         fontSize: 10,
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                       ),
//                                                     ),
//                                                   ),
//                                                 ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//
//                                       /// NAME & PRICE
//                                       Expanded(
//                                         flex: 2,
//                                         child: Padding(
//                                           padding: const EdgeInsets.all(10),
//                                           child: Column(
//                                             mainAxisAlignment:
//                                                 MainAxisAlignment.center,
//                                             children: [
//                                               Text(
//                                                 p.name.toUpperCase(),
//                                                 textAlign: TextAlign.center,
//                                                 style: const TextStyle(
//                                                   fontWeight: FontWeight.bold,
//                                                   fontSize: 14,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 4),
//                                               Text(
//                                                 "₹${p.price.toInt()}",
//                                                 style: TextStyle(
//                                                   color: Theme.of(
//                                                     context,
//                                                   ).colorScheme.secondary,
//                                                   fontWeight: FontWeight.bold,
//                                                   fontSize: 16,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//
//                   const VerticalDivider(width: 1),
//
//                   Expanded(
//                     flex: 3,
//                     child: SizedBox.expand(
//                       child: Container(
//                         margin: EdgeInsets.only(
//                           top: 14,
//                           bottom: 14,
//                           right: 10,
//                           left: 10,
//                         ),
//                         // color: Colors.white,
//                         decoration: BoxDecoration(
//                           color: Theme.of(context).colorScheme.surface,
//                           borderRadius: BorderRadius.circular(29),
//                         ),
//                         padding: const EdgeInsets.only(
//                           left: 10,
//                           right: 10,
//                           top: 0,
//                           bottom: 0,
//                         ),
//                         child: Column(
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 // const SizedBox(height: 10),
//                                 // const Divider(height: 10),
//                                 const Text(
//                                   "Order Details",
//                                   style: TextStyle(
//                                     fontSize: 20,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 IconButton(
//                                   icon: const Icon(
//                                     Icons.delete_sweep_outlined,
//                                     color: Colors.redAccent,
//                                   ),
//                                   onPressed: () =>
//                                       setState(() => orderItems.clear()),
//                                 ),
//                               ],
//                             ),
//
//                             // const SizedBox(height: 10),
//                             const Divider(height: 5),
//
//                             // const SizedBox(height: 10),
//                             Expanded(
//                               child: (() {
//                                 // --- GROUPING LOGIC ---
//                                 Map<String, List<CartItem>> groupedItems = {};
//                                 for (var item in orderItems) {
//                                   groupedItems
//                                       .putIfAbsent(item.product.code, () => [])
//                                       .add(item);
//                                 }
//
//                                 return ListView.builder(
//                                   itemCount: groupedItems.length,
//                                   itemBuilder: (c, i) {
//                                     String code = groupedItems.keys.elementAt(
//                                       i,
//                                     );
//                                     List<CartItem> items = groupedItems[code]!;
//                                     Product p = items.first.product;
//                                     int qty = items.length;
//
//                                     return ListTile(
//                                       contentPadding: EdgeInsets.zero,
//                                       title: Text(
//                                         p.name.toUpperCase(),
//                                         style: const TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//
//                                       /// Qty + Price
//                                       subtitle: Text(
//                                         "$qty ${p.unit} x ₹${p.price.toInt()}",
//                                       ),
//
//                                       trailing: Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           /// MINUS
//                                           IconButton(
//                                             icon: const Icon(
//                                               Icons.remove_circle_outline,
//                                               color: Colors.redAccent,
//                                               size: 22,
//                                             ),
//                                             onPressed: () {
//                                               setState(() {
//                                                 int indexToRemove = orderItems
//                                                     .indexWhere(
//                                                       (item) =>
//                                                           item.product.code ==
//                                                           code,
//                                                     );
//                                                 if (indexToRemove != -1) {
//                                                   orderItems.removeAt(
//                                                     indexToRemove,
//                                                   );
//                                                 }
//                                               });
//                                             },
//                                           ),
//
//                                           /// QUANTITY
//                                           Text(
//                                             "$qty",
//                                             style: const TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               fontSize: 16,
//                                             ),
//                                           ),
//
//                                           /// PLUS
//                                           IconButton(
//                                             icon: Icon(
//                                               Icons.add_circle_outline,
//                                               color: Theme.of(
//                                                 context,
//                                               ).colorScheme.secondary,
//                                               size: 22,
//                                             ),
//                                             onPressed: () {
//                                               setState(() {
//                                                 orderItems.add(
//                                                   CartItem(
//                                                     product: p,
//                                                     uniqueLineId: DateTime.now()
//                                                         .millisecondsSinceEpoch
//                                                         .toString(),
//                                                   ),
//                                                 );
//                                               });
//                                             },
//                                           ),
//
//                                           const SizedBox(width: 6),
//
//                                           /// TOTAL PRICE
//                                           Text(
//                                             "₹${(p.price * qty).toInt()}",
//                                             style: const TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               fontSize: 16,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     );
//                                   },
//                                 );
//                               }()),
//                             ),
//
//                             const Divider(height: 10),
//                             _row("Subtotal", "₹${subtotal.toStringAsFixed(2)}"),
//                             _row("CGST (2.5%)", "₹${cgst.toStringAsFixed(2)}"),
//                             _row("SGST (2.5%)", "₹${sgst.toStringAsFixed(2)}"),
//                             const SizedBox(height: 12),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 const Text(
//                                   "TOTAL",
//                                   style: TextStyle(
//                                     fontSize: 24,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 Text(
//                                   "₹${finalTotal.toInt()}",
//                                   style: TextStyle(
//                                     fontSize: 24,
//                                     fontWeight: FontWeight.bold,
//                                     color: Theme.of(
//                                       context,
//                                     ).colorScheme.secondary,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 10),
//
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: OutlinedButton(
//                                     onPressed: _holdOrderWithCustomerDialog,
//                                     child: const Text("HOLD"),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 10),
//                                 Expanded(
//                                   child: OutlinedButton(
//                                     onPressed: _openHoldOrdersScreen,
//                                     child: const Text("HOLD LIST"),
//                                   ),
//                                 ),
//                               ],
//                             ),
//
//                             const SizedBox(height: 10),
//
//                             _paymentSwitch(),
//                             const SizedBox(height: 12),
//                             // const SizedBox(height: 25),
//                             SizedBox(
//                               width: double.infinity,
//                               height: 45,
//                               child: ElevatedButton(
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: Theme.of(
//                                     context,
//                                   ).colorScheme.primary,
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(15),
//                                   ),
//                                 ),
//                                 onPressed: () => _completeOrder(
//                                   finalTotal,
//                                   cgst,
//                                   sgst,
//                                   subtotal,
//                                 ),
//                                 child: Text(
//                                   "PRINT RECEIPT",
//                                   style: TextStyle(
//                                     color: Theme.of(
//                                       context,
//                                     ).colorScheme.surface,
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                     letterSpacing: 1.2,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _row(String l, String v) => Padding(
//     padding: const EdgeInsets.symmetric(vertical: 4),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           l,
//           style: TextStyle(
//             color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
//           ),
//         ),
//         Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
//       ],
//     ),
//   );
//
//   void _showAddEditItemDialog(BuildContext context, {Product? existing}) {
//     // pickedImage = existing?.imageBytes;
//     Uint8List? localImage = existing?.imageBytes;
//
//     final codeCtrl = TextEditingController(text: existing?.code ?? "");
//     final nameCtrl = TextEditingController(text: existing?.name ?? "");
//     final rateCtrl = TextEditingController(
//       text: existing?.price.toString() ?? "",
//     );
//     final newCatCtrl = TextEditingController();
//
//     String? selUnit = existing?.unit ?? "Plate";
//     String? selCat = existing?.category;
//
//     showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setDialogState) => AlertDialog(
//           backgroundColor: Theme.of(context).colorScheme.surface,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           title: Center(
//             child: Text(
//               existing == null ? "Add New Product" : "Edit Product",
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//           ),
//           content: SingleChildScrollView(
//             child: SizedBox(
//               width: 400,
//               child: Column(
//                 children: [
//                   InkWell(
//                     onTap: () => pickImage(
//                       setDialogState,
//                       (bytes) => localImage = bytes,
//                     ),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(12),
//                       child: AspectRatio(
//                         aspectRatio: 16 / 9,
//                         child: Container(
//                           color: Theme.of(context).colorScheme.surfaceVariant,
//                           child: localImage == null
//                               // child: pickedImage == null
//                               ? Center(
//                                   child: Text(
//                                     "Tap to select image",
//                                     style: TextStyle(
//                                       color: Theme.of(
//                                         context,
//                                       ).colorScheme.onSurface.withOpacity(0.6),
//                                     ),
//                                   ),
//                                 )
//                               : Image.memory(localImage!, fit: BoxFit.cover),
//                         ),
//                       ),
//                     ),
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   TextField(
//                     controller: codeCtrl,
//                     enabled: existing == null, // LOCK CODE ON EDIT
//                     decoration: const InputDecoration(
//                       labelText: "Item Code",
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   TextField(
//                     controller: nameCtrl,
//                     decoration: const InputDecoration(
//                       labelText: "Item Name",
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   DropdownButtonFormField<String>(
//                     value: selCat,
//                     items:
//                         categories
//                             .where((c) => c != "All")
//                             .map(
//                               (c) => DropdownMenuItem(value: c, child: Text(c)),
//                             )
//                             .toList() +
//                         [
//                           const DropdownMenuItem(
//                             value: "NEW",
//                             child: Text("+ Add New Category"),
//                           ),
//                         ],
//                     onChanged: (v) => setDialogState(() => selCat = v),
//                     decoration: const InputDecoration(
//                       labelText: "Category",
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//
//                   if (selCat == "NEW")
//                     Padding(
//                       padding: const EdgeInsets.only(top: 10),
//                       child: TextField(
//                         controller: newCatCtrl,
//                         decoration: const InputDecoration(
//                           labelText: "New Category",
//                           border: OutlineInputBorder(),
//                         ),
//                       ),
//                     ),
//
//                   const SizedBox(height: 10),
//
//                   DropdownButtonFormField<String>(
//                     value: selUnit,
//                     items: ["Plate", "Pc", "Liter", "Kg"]
//                         .map((u) => DropdownMenuItem(value: u, child: Text(u)))
//                         .toList(),
//                     onChanged: (v) => setDialogState(() => selUnit = v),
//                     decoration: const InputDecoration(
//                       labelText: "Unit",
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   TextField(
//                     controller: rateCtrl,
//                     keyboardType: TextInputType.number,
//                     decoration: const InputDecoration(
//                       labelText: "Price",
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           actions: [
//             if (existing != null)
//               TextButton(
//                 onPressed: () {
//                   if (_isProductInCurrentOrder(existing)) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text(
//                           "Cannot delete item. It is currently in the order.",
//                         ),
//                       ),
//                     );
//                     return;
//                   }
//
//                   _confirmDeleteProduct(existing);
//                 },
//                 child: const Text(
//                   "DELETE",
//                   style: TextStyle(color: Colors.red),
//                 ),
//               ),
//
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("CANCEL", style: TextStyle(color: Colors.red)),
//             ),
//
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Theme.of(context).colorScheme.primary,
//               ),
//               onPressed: () {
//                 final finalCat = selCat == "NEW" ? newCatCtrl.text : selCat;
//
//                 if (codeCtrl.text.trim().isEmpty ||
//                     nameCtrl.text.trim().isEmpty ||
//                     rateCtrl.text.trim().isEmpty ||
//                     finalCat == null) {
//                   return;
//                 }
//
//                 if (existing == null &&
//                     productBox.containsKey(codeCtrl.text.trim())) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text("Item Code already exists")),
//                   );
//                   return;
//                 }
//
//                 final product = Product(
//                   code: codeCtrl.text,
//                   name: nameCtrl.text,
//                   category: finalCat,
//                   unit: selUnit!,
//                   price: double.parse(rateCtrl.text),
//                   imageBytes: localImage,
//                 );
//
//                 _addOrUpdateProduct(product, existing: existing);
//                 // _loadProducts();
//
//                 Navigator.pop(context);
//               },
//               child: Text(
//                 existing == null ? "SAVE ITEM" : "UPDATE ITEM",
//                 style: TextStyle(color: Theme.of(context).colorScheme.surface),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _paymentSwitch() {
//     return Container(
//       height: 35,
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade200,
//         borderRadius: BorderRadius.circular(30),
//       ),
//       child: Row(
//         children: [
//           _paymentButton("CASH"),
//           _paymentButton("CARD"),
//           _paymentButton("UPI"),
//         ],
//       ),
//     );
//   }
//
//   Widget _paymentButton(String mode) {
//     final bool isActive = selectedPaymentMode == mode;
//
//     return Expanded(
//       child: GestureDetector(
//         onTap: () {
//           setState(() {
//             selectedPaymentMode = mode;
//           });
//         },
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           alignment: Alignment.center,
//           decoration: BoxDecoration(
//             color: isActive ? const Color(0xFF3B5F8A) : Colors.transparent,
//             borderRadius: BorderRadius.circular(25),
//           ),
//           child: Text(
//             mode,
//             style: TextStyle(
//               color: isActive ? Colors.white : Colors.black54,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

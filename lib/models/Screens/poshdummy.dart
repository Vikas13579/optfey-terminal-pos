// import 'dart:typed_data';
// import 'package:image_picker/image_picker.dart';
//
// import 'package:flutter/material.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'dart:async';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
//
// import '../../main.dart';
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
//       'dateTime': DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
//       'subtotal': subtotal,
//       'cgst': cgst,
//       'sgst': sgst,
//       'total': total,
//       'items': formattedItems,
//       'staff': Hive.box('authBox').get('staffName') ?? 'User',
//       'paymentMode': selectedPaymentMode,
//       'status': 'COMPLETED',
//     };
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
//                     ),
//                     // DYNAMIC                  pw.Text("TELANGANA", style: const pw.TextStyle(fontSize: 8)),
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
//   List<Product> get filtered {
//     return allProducts.where((p) {
//       final matchesSearch = p.name.toLowerCase().contains(
//         searchQuery.toLowerCase(),
//       );
//
//       final matchesCat =
//           selectedCategory == "All" || p.category == selectedCategory;
//
//       return matchesSearch && matchesCat;
//     }).toList();
//   }
//
//   Widget _topBar(bool isMobile) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       color: Theme.of(context).colorScheme.primary,
//       child: Row(
//         children: [
//           IconButton(
//             icon: const Icon(Icons.menu, color: Colors.white),
//             onPressed: () => _scaffoldKey.currentState?.openDrawer(),
//           ),
//
//           /// TITLE + SUBTITLE
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 /// SHOP NAME
//                 Text(
//                   Hive.box(
//                         'authBox',
//                       ).get('vendorName')?.toString().toUpperCase() ??
//                       "POS SYSTEM",
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//
//                 /// OPERATOR + TIME
//                 Text(
//                   isMobile
//                       ? DateFormat('hh:mm a').format(DateTime.now())
//                       : "Operator: ${Hive.box('authBox').get('staffName') ?? 'User'} | $_timeString",
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(color: Colors.white70, fontSize: 11),
//                 ),
//               ],
//             ),
//           ),
//
//           /// SEARCH (DESKTOP/TABLET ONLY)
//           if (!isMobile)
//             Container(
//               width: 260,
//               height: 38,
//               decoration: BoxDecoration(
//                 color: Colors.white24,
//                 borderRadius: BorderRadius.circular(25),
//               ),
//               child: TextField(
//                 onChanged: (v) => setState(() => searchQuery = v),
//                 style: const TextStyle(color: Colors.white),
//                 decoration: const InputDecoration(
//                   hintText: "Search menu...",
//                   hintStyle: TextStyle(color: Colors.white70),
//                   prefixIcon: Icon(Icons.search, color: Colors.white70),
//                   border: InputBorder.none,
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildHeader(bool isMobile) {
//     return Column(
//       children: [
//         _topBar(isMobile),
//
//         /// MOBILE SEARCH BAR
//         if (isMobile)
//           Padding(
//             padding: const EdgeInsets.all(10),
//             child: Container(
//               height: 42,
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade200,
//                 borderRadius: BorderRadius.circular(25),
//               ),
//               child: TextField(
//                 onChanged: (v) => setState(() => searchQuery = v),
//                 decoration: const InputDecoration(
//                   prefixIcon: Icon(Icons.search),
//                   hintText: "Search menu...",
//                   border: InputBorder.none,
//                 ),
//               ),
//             ),
//           ),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     double width = MediaQuery.of(context).size.width;
//     final bool isMobile = width < 600;
//     final bool isTablet = width >= 600 && width < 1100;
//     final bool isDesktop = width >= 1100;
//
//     // final filtered = allProducts.where((p) {
//     //   final matchesSearch = p.name.toLowerCase().contains(
//     //     searchQuery.toLowerCase(),
//     //   );
//     //   final matchesCat =
//     //       selectedCategory == "All" || p.category == selectedCategory;
//     //   return matchesSearch && matchesCat;
//     // }).toList();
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
//           // _topBar(isMobile),
//           _buildHeader(isMobile),
//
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
//
//               child: isMobile
//                   ? _mobileLayout()
//                   : _desktopLayout(isTablet, isDesktop),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ================= PRODUCT SECTION =================
//
//   Widget _productSection(bool isMobile, bool isTablet) {
//     return Column(
//       children: [
//         const SizedBox(height: 20),
//         _categoryBar(),
//         const SizedBox(height: 10),
//         Expanded(child: _productGrid(isMobile, isTablet)),
//       ],
//     );
//   }
//
//   Widget _categoryBar() {
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: Theme.of(context).colorScheme.surface,
//         borderRadius: BorderRadius.circular(30),
//         boxShadow: [
//           BoxShadow(
//             color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
//             blurRadius: 18,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         child: Row(
//           children: categories.map((cat) {
//             bool isSel = selectedCategory == cat;
//
//             return GestureDetector(
//               onTap: () => setState(() => selectedCategory = cat),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 28,
//                   vertical: 12,
//                 ),
//                 decoration: BoxDecoration(
//                   color: isSel
//                       ? Theme.of(context).colorScheme.primary
//                       : Colors.transparent,
//                   borderRadius: BorderRadius.circular(25),
//                 ),
//                 child: Text(
//                   cat,
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     color: isSel
//                         ? Theme.of(context).colorScheme.onPrimary
//                         : Theme.of(context).colorScheme.onSurface,
//                   ),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }
//
//   Widget _productGrid(bool isMobile, bool isTablet) {
//     final filtered = allProducts.where((p) {
//       final matchesSearch = p.name.toLowerCase().contains(
//         searchQuery.toLowerCase(),
//       );
//       final matchesCat =
//           selectedCategory == "All" || p.category == selectedCategory;
//       return matchesSearch && matchesCat;
//     }).toList();
//
//     return GridView.builder(
//       padding: const EdgeInsets.all(20),
//       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: isMobile
//             ? 2
//             : isTablet
//             ? 3
//             : 4,
//         crossAxisSpacing: 18,
//         mainAxisSpacing: 18,
//         childAspectRatio: isMobile ? 0.65 : 0.70,
//       ),
//       itemCount: filtered.length,
//       itemBuilder: (context, i) {
//         final p = filtered[i];
//
//         int count = orderItems
//             .where((item) => item.product.code == p.code)
//             .length;
//
//         return GestureDetector(
//           onTap: () {
//             setState(() {
//               orderItems.add(
//                 CartItem(
//                   product: p,
//                   uniqueLineId: DateTime.now().millisecondsSinceEpoch
//                       .toString(),
//                 ),
//               );
//             });
//           },
//           child: Container(
//             decoration: BoxDecoration(
//               color: Theme.of(context).colorScheme.surface,
//               borderRadius: BorderRadius.circular(22),
//               boxShadow: [
//                 BoxShadow(
//                   color: Theme.of(
//                     context,
//                   ).colorScheme.primary.withOpacity(0.15),
//                   blurRadius: 18,
//                   offset: const Offset(0, 6),
//                 ),
//               ],
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 // IMAGE
//                 AspectRatio(
//                   aspectRatio: 1,
//                   child: Stack(
//                     children: [
//                       ClipRRect(
//                         borderRadius: const BorderRadius.only(
//                           topLeft: Radius.circular(22),
//                           topRight: Radius.circular(22),
//                         ),
//                         child: p.imageBytes != null
//                             ? Image.memory(
//                                 p.imageBytes!,
//                                 fit: BoxFit.cover,
//                                 width: double.infinity,
//                                 height: double.infinity,
//                               )
//                             : const Center(
//                                 child: Icon(Icons.fastfood, size: 40),
//                               ),
//                       ),
//
//                       if (count > 0)
//                         Positioned(
//                           top: 8,
//                           right: 8,
//                           child: CircleAvatar(
//                             radius: 12,
//                             backgroundColor: Colors.red,
//                             child: Text(
//                               "$count",
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 8),
//
//                 // NAME
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8),
//                   child: Text(
//                     p.name.toUpperCase(),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 4),
//
//                 // PRICE
//                 Text(
//                   "₹${p.price.toInt()}",
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     fontSize: 15,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.green,
//                   ),
//                 ),
//
//                 const SizedBox(height: 8),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   // ================= ORDER PANEL =================
//
//   Widget _orderSection() {
//     return Container(
//       margin: const EdgeInsets.all(10),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Theme.of(context).colorScheme.surface,
//         borderRadius: BorderRadius.circular(25),
//       ),
//       child: _orderDetailsPanel(),
//     );
//   }
//
//   Widget _orderDetailsPanel() {
//     Map<String, List<CartItem>> grouped = {};
//     for (var item in orderItems) {
//       grouped.putIfAbsent(item.product.code, () => []).add(item);
//     }
//
//     double subtotal = orderItems.fold(0, (s, e) => s + e.product.price);
//     double cgst = subtotal * 0.025;
//     double sgst = subtotal * 0.025;
//     double total = subtotal + cgst + sgst;
//
//     return Column(
//       children: [
//         const Text(
//           "ORDER DETAILS",
//           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//         ),
//         const Divider(),
//
//         Expanded(
//           child: ListView(
//             children: grouped.entries.map((e) {
//               final p = e.value.first.product;
//               final qty = e.value.length;
//
//               return ListTile(
//                 title: Text(p.name.toUpperCase()),
//                 subtitle: Text("$qty x ₹${p.price.toInt()}"),
//                 trailing: Text("₹${(p.price * qty).toInt()}"),
//               );
//             }).toList(),
//           ),
//         ),
//
//         const Divider(),
//         _row("Subtotal", "₹${subtotal.toStringAsFixed(2)}"),
//         _row("CGST", "₹${cgst.toStringAsFixed(2)}"),
//         _row("SGST", "₹${sgst.toStringAsFixed(2)}"),
//         _row("TOTAL", "₹${total.toInt()}"),
//
//         const SizedBox(height: 10),
//
//         Row(
//           children: [
//             Expanded(
//               child: OutlinedButton(
//                 onPressed: _holdOrderWithCustomerDialog,
//                 child: const Text("HOLD"),
//               ),
//             ),
//             const SizedBox(width: 10),
//             Expanded(
//               child: OutlinedButton(
//                 onPressed: _openHoldOrdersScreen,
//                 child: const Text("HOLD LIST"),
//               ),
//             ),
//           ],
//         ),
//
//         const SizedBox(height: 10),
//
//         SizedBox(
//           width: double.infinity,
//           height: 45,
//           child: ElevatedButton(
//             onPressed: () => _completeOrder(total, cgst, sgst, subtotal),
//             child: const Text("PRINT RECEIPT"),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildCategoryBar() {
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: Theme.of(context).colorScheme.surface,
//         borderRadius: BorderRadius.circular(30),
//       ),
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         child: Row(
//           children: categories.map((cat) {
//             bool isSel = selectedCategory == cat;
//             return GestureDetector(
//               onTap: () => setState(() => selectedCategory = cat),
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 10,
//                 ),
//                 child: Text(
//                   cat,
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     color: isSel
//                         ? Theme.of(context).colorScheme.primary
//                         : Colors.grey,
//                   ),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildProductGrid(bool isMobile, bool isTablet) {
//     return GridView.builder(
//       padding: const EdgeInsets.all(20),
//       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: isMobile
//             ? 2
//             : isTablet
//             ? 3
//             : 4,
//         crossAxisSpacing: 18,
//         mainAxisSpacing: 18,
//         childAspectRatio: isMobile ? 0.75 : 0.68,
//       ),
//       itemCount: filtered.length,
//       itemBuilder: (context, i) {
//         final p = filtered[i];
//
//         return GestureDetector(
//           onTap: () => setState(() {
//             orderItems.add(
//               CartItem(
//                 product: p,
//                 uniqueLineId: DateTime.now().millisecondsSinceEpoch.toString(),
//               ),
//             );
//           }),
//           child: Card(
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Center(
//               child: Text(p.name.toUpperCase(), textAlign: TextAlign.center),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildOrderPanel() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Theme.of(context).colorScheme.surface,
//         borderRadius: BorderRadius.circular(25),
//       ),
//       child: Column(
//         children: [
//           const Text(
//             "Order Details",
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//           ),
//           const Divider(),
//           Expanded(
//             child: ListView.builder(
//               itemCount: orderItems.length,
//               itemBuilder: (c, i) {
//                 return ListTile(
//                   title: Text(orderItems[i].product.name.toUpperCase()),
//                 );
//               },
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
//   Widget _mobileLayout() {
//     return Column(
//       children: [
//         Expanded(child: _productGrid(true, false)),
//         _mobileBottomBar(),
//       ],
//     );
//   }
//
//   Widget _desktopLayout(bool isTablet, bool isDesktop) {
//     return Row(
//       children: [
//         Expanded(flex: 7, child: _productSection(false, isTablet)),
//         const VerticalDivider(width: 1),
//         Expanded(flex: 3, child: _orderSection()),
//       ],
//     );
//   }
//
//   Widget _mobileBottomBar() {
//     double subtotal = orderItems.fold(0, (s, e) => s + e.product.price);
//     double total = subtotal * 1.05;
//
//     return Container(
//       padding: const EdgeInsets.all(12),
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           minimumSize: const Size(double.infinity, 50),
//         ),
//         onPressed: () => _showOrderBottomSheet(),
//         child: Text("VIEW ORDER  ₹${total.toInt()}"),
//       ),
//     );
//   }
//
//   void _showOrderBottomSheet() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (_) => SizedBox(
//         height: MediaQuery.of(context).size.height * 0.75,
//         child: _orderSection(),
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

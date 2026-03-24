import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:posapp/widgets/floating_menu_pro.dart';
import 'package:printing/printing.dart';
import 'package:image_picker/image_picker.dart';

// --- YOUR CUSTOM IMPORTS ---
import '../../widgets/FloatingMenu.dart';
import '../cart_item.dart';
import '../pos_controler.dart';
import '../product.dart';
import 'Hold_Orders_screen.dart';

// --- TERMINAL THEME CONSTANTS ---
const kPrimary = Color(0xFF00FFD1); // Neon Cyan
const kBg = Color(0xFF0D0D0D); // Deep Space Black
const kPanel = Color(0xFF1A1A1A); // Terminal Gray
const kDanger = Color(0xFFFF4D4D); // Alert Red
const kSuccess = Color(0xFF00FF88); // Success Green

class PosDashboard extends StatefulWidget {
  final VoidCallback onThemeChanged;
  const PosDashboard({super.key, required this.onThemeChanged});

  @override
  State<PosDashboard> createState() => _PosDashboardState();
}

class _PosDashboardState extends State<PosDashboard> {
  // --- BOXES & KEYS ---
  final holdBox = Hive.box('holdOrdersBox');
  final productBox = Hive.box('inventoryBox');
  final ordersBox = Hive.box('ordersBox');
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final picker = ImagePicker();

  final TextEditingController discountController = TextEditingController();

  // --- STATE VARIABLES ---
  List<Product> allProducts = [];

  final pos = PosController.instance;

  List<String> categories = ["All"];
  String selectedCategory = "All";
  String searchQuery = "";
  String selectedPaymentMode = "CASH";
  late String _timeString;
  late Timer _timer;

  double discountValue = 0.0;
  String discountType = "FLAT"; // FLAT or PERCENT

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) => _updateTime());
  }

  void _updateTime() {
    if (!mounted) return;
    setState(() {
      _timeString = DateFormat(
        'EEEE, MMM d | hh:mm:ss a',
      ).format(DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  // --- CORE LOGIC: PRODUCT MANAGEMENT ---

  void _loadProducts() {
    final stored = productBox.values.toList();
    setState(() {
      allProducts = stored.map((m) => Product.fromMap(m as Map)).toList();
      categories = ["All"];
      for (var p in allProducts) {
        if (!categories.contains(p.category)) categories.add(p.category);
      }
    });
  }

  void _addOrUpdateProduct(Product p, {Product? existing}) {
    if (existing != null && existing.code != p.code) {
      productBox.delete(existing.code);
    }
    productBox.put(p.code, p.toMap());
    _loadProducts();
  }

  void _confirmDeleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kPanel,
        title: Text("DELETE_ITEM", style: GoogleFonts.orbitron(color: kDanger)),
        content: Text(
          "Confirm removal of ${product.name}?",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kDanger),
            onPressed: () {
              productBox.delete(product.code);
              _loadProducts();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("DELETE"),
          ),
        ],
      ),
    );
  }

  // --- CORE LOGIC: ORDER PROCESSING ---

  String generateInvoiceNumber() {
    final box = Hive.box('invoiceBox');
    int last = box.get('lastInvoice', defaultValue: 0);
    int next = last + 1;
    box.put('lastInvoice', next);
    return "INV-${next.toString().padLeft(6, '0')}";
  }

  void _completeOrder(
    double total,
    double cgst,
    double sgst,
    double subtotal,
    double discount,
  ) async {
    if (pos.currentOrder.isEmpty) return;

    Map<String, List<CartItem>> grouped = {};
    for (var item in pos.currentOrder) {
      grouped.putIfAbsent(item.product.code, () => []).add(item);
    }

    for (var item in pos.currentOrder) {
      final data = productBox.get(item.product.code);

      if (data != null) {
        int stock = data['stock'] ?? 0;

        if (stock <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${item.product.name} OUT OF STOCK")),
          );
          return;
        }

        data['stock'] = stock - 1;
        productBox.put(item.product.code, data);
      }
    }

    final invoiceNo = generateInvoiceNumber();
    await _printReceipt(
      invoiceNo,
      total,
      cgst,
      sgst,
      subtotal,
      grouped,
      discount,
    );

    final orderData = {
      'orderId': invoiceNo,
      'dateTime': DateTime.now().toIso8601String(),
      'subtotal': subtotal,
      'cgst': cgst,
      'sgst': sgst,
      'total': total,
      'paymentMode': selectedPaymentMode,
      'staff': Hive.box('authBox').get('staffName') ?? 'CASHIER_1',
      'items': grouped.entries.map((e) {
        final p = e.value.first.product;
        return {
          'code': p.code,
          'name': p.name,
          'price': p.price,
          'qty': e.value.length,
          'amount': p.price * e.value.length,
        };
      }).toList(),
    };

    try {
      await ordersBox.add(orderData);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to save order")));
      return;
    }
    setState(() {
      pos.clear();
      selectedPaymentMode = "CASH";
      discountValue = 0.0;
      discountType = "FLAT";
      discountController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("TRANSACTION_LOGGED"),
        backgroundColor: kSuccess,
      ),
    );
  }

  // --- HOLD LOGIC ---

  void _holdOrderWithCustomerDialog() {
    if (pos.currentOrder.isEmpty) return;

    final nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kPanel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Colors.white10),
        ),
        title: Text(
          "HOLD_TRANSACTION",
          style: GoogleFonts.orbitron(color: kPrimary, fontSize: 16),
        ),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: "CUSTOMER_REF / TABLE_NO",
            labelStyle: const TextStyle(color: Colors.white38, fontSize: 12),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: kPrimary.withOpacity(0.3)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "CANCEL",
              style: TextStyle(color: Colors.white24),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                _saveHoldOrder(nameCtrl.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text(
              "HOLD",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _saveHoldOrder(String customerName) {
    final pos = PosController.instance;

    Map<String, List<CartItem>> grouped = {};

    for (var item in pos.currentOrder) {
      grouped.putIfAbsent(item.product.code, () => []).add(item);
    }

    double subtotal = pos.subtotal;

    final holdId = "HOLD-${DateTime.now().millisecondsSinceEpoch}";

    holdBox.put(holdId, {
      "holdId": holdId,
      "customer": customerName,
      "time": DateFormat('hh:mm a').format(DateTime.now()),
      "paymentMode": selectedPaymentMode,
      "total": subtotal,
      "items": grouped.entries.map((e) {
        final p = e.value.first.product;
        return {
          "code": p.code,
          "name": p.name,
          "price": p.price,
          "qty": e.value.length,
        };
      }).toList(),
    });

    setState(() => pos.clear());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: kPanel,
        content: Text(
          "ORDER_ON_HOLD: $customerName",
          style: TextStyle(color: kPrimary),
        ),
      ),
    );
  }

  Future<void> _openHoldOrdersScreen() async {
    final data = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HoldOrdersScreen()),
    );

    if (!mounted || data == null) return;

    final pos = PosController.instance;
    pos.clear();

    for (var e in data["items"]) {
      final p = allProducts.firstWhere(
            (prod) => prod.code == e["code"],
        orElse: () => Product(
          code: e["code"],
          name: e["name"],
          price: e["price"],
          category: "Restored",
          unit: "Pc",
          stock: 0,
        ),
      );

      int availableQty = p.stock;
      int requestedQty = (e["qty"] as num?)?.toInt() ?? 0;

      int finalQty = availableQty < requestedQty ? availableQty : requestedQty;

      if (finalQty < requestedQty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${p.name}: Only $finalQty available (was $requestedQty)",
            ),
          ),
        );
      }

      for (int i = 0; i < finalQty; i++) {
        pos.add(p);
      }
    }

    setState(() {
      selectedPaymentMode = data["paymentMode"];
    });

    holdBox.delete(data["holdId"]);
  }

  // --- UI BUILD ---

  @override
  Widget build(BuildContext context) {
    final filtered = allProducts.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(
        searchQuery.toLowerCase(),
      );
      final matchesCat =
          selectedCategory == "All" || p.category == selectedCategory;
      return matchesSearch && matchesCat;
    }).toList();

    double subtotal = pos.subtotal;

    // 🔴 APPLY DISCOUNT
    double discountAmount = discountType == "PERCENT"
        ? (subtotal * discountValue / 100)
        : discountValue;

    if (discountAmount > subtotal) {
      discountAmount = subtotal;
    }

    double taxable = subtotal - discountAmount;

    // safety
    if (taxable < 0) taxable = 0;

    double cgst = taxable * 0.025;
    double sgst = taxable * 0.025;

    double finalTotal = taxable + cgst + sgst;

    // double subtotal = orderItems.fold(
    //   0.0,
    //   (sum, item) => sum + item.product.price,
    // );
    // double cgst = subtotal * 0.025;
    // double sgst = subtotal * 0.025;
    // double finalTotal = subtotal + cgst + sgst;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: kBg,
      drawer: FloatingMenuPro(
        staffName: Hive.box('authBox').get('staffName'),
        onAddItem: () => _showAddEditItemDialog(context),
        onThemeChanged: widget.onThemeChanged,
        onShowHoldOrders: _openHoldOrdersScreen,
      ),
      body: Row(
        children: [
          _buildTerminalNavRail(),
          Expanded(
            flex: 7,
            child: Column(
              children: [
                _buildEliteHeader(),
                _buildCategoryRibbon(),
                Expanded(child: _buildProductGrid(filtered)),
              ],
            ),
          ),
          _buildManifestHUD(subtotal, cgst, sgst, finalTotal, discountAmount),
        ],
      ),
    );
  }

  // --- COMPONENTS ---

  Widget _buildProductGrid(List<Product> products) {
    return GridView.builder(
      padding: const EdgeInsets.all(25),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 0.85,
      ),
      itemCount: products.length,
      itemBuilder: (context, i) {
        final p = products[i];
        int count = pos.getCount(p.code);
        return GestureDetector(
          onLongPress: () => _showAddEditItemDialog(context, existing: p),
            onTap: () {
              int currentCount = pos.getCount(p.code);

              if (currentCount >= p.stock) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${p.name} OUT OF STOCK")),
                );
                return;
              }

              setState(() {
                pos.add(p);
              });
            },
          child: _eliteProductCard(p, count),
        );
      },
    );
  }

  Widget _eliteProductCard(Product p, int count) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: kPanel.withOpacity(0.4),
            border: Border.all(
              color: count > 0 ? kPrimary : Colors.white.withOpacity(0.05),
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              Expanded(
                flex: 3,

                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: Stack(
                    children: [
                      SizedBox.expand(
                        child: p.imageBytes != null
                            ? Image.memory(p.imageBytes!, fit: BoxFit.cover)
                            : Icon(
                                Icons.fastfood,
                                color: Colors.white10,
                                size: 50,
                              ),
                      ),
                      if (count > 0)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: kPrimary,
                            child: Text(
                              "$count",
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Text(
                          "Stock: ${p.stock}",
                          style: TextStyle(
                            color: p.stock > 0 ? Colors.white38 : kDanger,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text(
                        p.name.toUpperCase(),
                        style: GoogleFonts.orbitron(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Spacer(),
                      Text(
                        "₹${p.price.toInt()}",
                        style: GoogleFonts.shareTechMono(
                          color: kPrimary,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManifestHUD(
    double sub,
    double cgst,
    double sgst,
    double total,
    double discount,
  ) {
    Map<String, List<CartItem>> grouped = {};
    for (var item in pos.currentOrder) {
      grouped.putIfAbsent(item.product.code, () => []).add(item);
    }

    return Container(
      width: 400,
      decoration: const BoxDecoration(
        color: kPanel,
        border: Border(left: BorderSide(color: Colors.white10)),
      ),
      child: Column(
        children: [
          _hudHeaderUI(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: grouped.length,
              itemBuilder: (c, i) => _manifestTile(grouped, i),
            ),
          ),
          _summaryPanel(sub, cgst, sgst, total, discount),
        ],
      ),
    );
  }

  Widget _hudHeaderUI() {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "ORDER_MANIFEST",
                    style: GoogleFonts.orbitron(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    "ITEMS: ${pos.currentOrder.length}",
                    style: GoogleFonts.shareTechMono(
                      color: kPrimary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.pause_circle_outline,
                      color: Colors.orangeAccent,
                    ),
                    onPressed: _holdOrderWithCustomerDialog,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.history_edu_outlined,
                      color: kPrimary,
                    ),
                    onPressed: _openHoldOrdersScreen,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_sweep_outlined,
                      color: kDanger,
                    ),
                    onPressed: () => setState(() => pos.clear()),
                  ),
                ],
              ),
            ],
          ),
          const Divider(color: Colors.white10),
        ],
      ),
    );
  }

  Widget _manifestTile(Map<String, List<CartItem>> grouped, int i) {
    String code = grouped.keys.elementAt(i);
    List<CartItem> items = grouped[code]!;
    Product p = items.first.product;
    int qty = items.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              p.name.toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          _qtyCounter(p, code, qty),
          const SizedBox(width: 10),
          Text(
            "₹${(p.price * qty).toInt()}",
            style: GoogleFonts.shareTechMono(color: kPrimary),
          ),
        ],
      ),
    );
  }

  Widget _qtyCounter(Product p, String code, int qty) {
    final pos = PosController.instance;

    return Row(
      children: [
        IconButton(
          icon: const Icon(
            Icons.remove_circle_outline,
            color: kDanger,
            size: 18,
          ),
          onPressed: () => setState(() {
            pos.removeOne(code);
          }),
        ),

        Text(
          "$qty",
          style: GoogleFonts.shareTechMono(color: Colors.white),
        ),

        IconButton(
          icon: const Icon(
            Icons.add_circle_outline,
            color: kPrimary,
            size: 18,
          ),
          onPressed: () {
            int currentCount = pos.getCount(code);

            if (currentCount >= p.stock) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("${p.name} OUT OF STOCK")),
              );
              return;
            }

            setState(() {
              pos.add(p);
            });
          },
        ),
      ],
    );
  }

  Future<void> _printReceipt(
    String inv,
    double total,
    double cgst,
    double sgst,
    double subtotal,
    Map<String, List<CartItem>> grouped,
    double discount, // ADD THIS
  ) async {
    final pdf = pw.Document();
    final auth = Hive.box('authBox');

    final now = DateTime.now();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // 🔥 SHOP NAME
              pw.Center(
                child: pw.Text(
                  auth.get('vendorName')?.toUpperCase() ?? "ZENIC POINT",
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),

              pw.SizedBox(height: 5),

              // 🔥 INVOICE DETAILS
              pw.Text("Invoice: $inv"),
              pw.Text("Date: ${DateFormat('dd-MM-yyyy hh:mm a').format(now)}"),
              pw.Text("Payment: $selectedPaymentMode"),

              pw.Divider(),

              // 🔥 ITEMS HEADER
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [pw.Text("Item"), pw.Text("Qty"), pw.Text("Amt")],
              ),

              pw.Divider(),

              // 🔥 ITEMS LIST
              ...grouped.entries.map((e) {
                final p = e.value.first.product;
                int qty = e.value.length;
                double amount = p.price * qty;

                return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(child: pw.Text(p.name)),
                    pw.Text("$qty x ${p.price.toInt()}"),
                    pw.Text(amount.toStringAsFixed(2)),
                  ],
                );
              }),

              pw.Divider(),

              // 🔥 BILL SUMMARY
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Subtotal"),
                  pw.Text(subtotal.toStringAsFixed(2)),
                ],
              ),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Discount"),
                  pw.Text("-${discount.toStringAsFixed(2)}"),
                ],
              ),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("CGST (2.5%)"),
                  pw.Text(cgst.toStringAsFixed(2)),
                ],
              ),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("SGST (2.5%)"),
                  pw.Text(sgst.toStringAsFixed(2)),
                ],
              ),

              pw.Divider(),

              // 🔥 GRAND TOTAL
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    "TOTAL",
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    total.toStringAsFixed(2),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),

              pw.SizedBox(height: 10),

              // 🔥 FOOTER
              pw.Center(child: pw.Text("Thank You! Visit Again")),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // Future<void> _printReceipt(
  //   String inv,
  //   double tot,
  //   double cgst,
  //   double sgst,
  //   double sub,
  //   Map<String, List<CartItem>> grouped,
  // ) async {
  //   final pdf = pw.Document();
  //   final auth = Hive.box('authBox');
  //   pdf.addPage(
  //     pw.Page(
  //       pageFormat: PdfPageFormat.roll80,
  //       build: (pw.Context context) => pw.Column(
  //         children: [
  //           pw.Center(
  //             child: pw.Text(
  //               auth.get('vendorName')?.toUpperCase() ?? "ZENIC POINT",
  //               style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
  //             ),
  //           ),
  //           pw.Divider(),
  //           ...grouped.entries.map(
  //             (e) => pw.Row(
  //               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
  //               children: [
  //                 pw.Text(e.value.first.product.name),
  //                 pw.Text("${e.value.length} x ${e.value.first.product.price}"),
  //               ],
  //             ),
  //           ),
  //           pw.Divider(),
  //           pw.Row(
  //             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
  //             children: [pw.Text("TOTAL"), pw.Text(tot.toStringAsFixed(2))],
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  //   await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  // }

  Widget _summaryPanel(
    double sub,
    double cgst,
    double sgst,
    double total,
    double discount,
  ) {
    return Container(
      padding: const EdgeInsets.all(25),
      color: Colors.black,
      child: Column(
        children: [
          // 🔴 ADD DISCOUNT UI HERE
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: discountController,
                      onChanged: (v) {
                        double value = double.tryParse(v) ?? 0.0;

                        if (value < 0) value = 0;
                        if (discountType == "PERCENT" && value > 100) {
                          value = 100;
                        }

                        setState(() {
                          discountValue = value;
                        });
                      },
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: discountType == "PERCENT"
                            ? "Discount (%)"
                            : "Discount (₹)",
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 110,
                    child: DropdownButtonFormField<String>(
                      value: discountType,
                      dropdownColor: kPanel,
                      items: ["FLAT", "PERCENT"]
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          discountType = v!;
                          discountValue = 0.0;
                          discountController.clear();
                        });
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 15),
          _row("SUBTOTAL", "₹$sub"),
          _row("DISCOUNT", "- ₹${discount.toStringAsFixed(2)}"),
          _row("CGST (2.5%)", "₹${cgst.toStringAsFixed(2)}"),
          _row("SGST (2.5%)", "₹${sgst.toStringAsFixed(2)}"),
          const Divider(color: Colors.white10, height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "GRAND_TOTAL",
                style: GoogleFonts.orbitron(color: kPrimary, fontSize: 10),
              ),

              Text(
                "₹${total.toStringAsFixed(2)}",
                style: GoogleFonts.orbitron(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _paymentSwitchHUD(),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor: Colors.black,
              ),
              onPressed: () => _completeOrder(total, cgst, sgst, sub, discount),
              child: Text(
                "EXECUTE_SALE",
                style: GoogleFonts.orbitron(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentSwitchHUD() {
    return Row(
      children: ["CASH", "CARD", "UPI"].map((m) {
        bool active = selectedPaymentMode == m;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => selectedPaymentMode = m),
            child: Container(
              margin: const EdgeInsets.all(2),
              height: 35,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? kPrimary : kBg,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                m,
                style: TextStyle(
                  color: active ? Colors.black : Colors.white24,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(l, style: const TextStyle(color: Colors.white, fontSize: 9)),
        Text(
          v,
          style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 12),
        ),
      ],
    ),
  );

  Widget _buildEliteHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: kPrimary),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "STATION_ALPHA_01",
                style: GoogleFonts.orbitron(color: kPrimary, fontSize: 16),
              ),
              Text(
                _timeString.toUpperCase(),
                style: GoogleFonts.shareTechMono(
                  color: Colors.white24,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildSearchHUD(),
        ],
      ),
    );
  }

  Widget _buildSearchHUD() {
    return Container(
      width: 300,
      height: 40,
      decoration: BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: TextField(
        onChanged: (v) => setState(() => searchQuery = v),
        style: const TextStyle(color: Colors.white, fontSize: 12),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search, color: kPrimary, size: 16),
          hintText: "SCAN_INVENTORY...",
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildCategoryRibbon() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (c, i) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: ChoiceChip(
            label: Text(categories[i].toUpperCase()),
            selected: selectedCategory == categories[i],
            onSelected: (s) => setState(() => selectedCategory = categories[i]),
            selectedColor: kPrimary,
            backgroundColor: kPanel,
            labelStyle: TextStyle(
              color: selectedCategory == categories[i]
                  ? Colors.black
                  : Colors.white24,
              fontSize: 10,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTerminalNavRail() {
    return Container(
      width: 70,
      color: Colors.black,
      child: Column(
        children: [
          const SizedBox(height: 30),
          const Icon(Icons.terminal, color: kPrimary),
          const Spacer(),
          _railIcon(Icons.shopping_cart),
          _railIcon(Icons.inventory),
          _railIcon(Icons.bar_chart),
          const Spacer(),
          _railIcon(Icons.power_settings_new, color: kDanger),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _railIcon(IconData i, {Color color = Colors.white10}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 15),
    child: Icon(i, color: color, size: 20),
  );

  void _showAddEditItemDialog(BuildContext context, {Product? existing}) {
    Uint8List? localImage = existing?.imageBytes;
    final codeCtrl = TextEditingController(text: existing?.code ?? "");
    final nameCtrl = TextEditingController(text: existing?.name ?? "");
    final rateCtrl = TextEditingController(
      text: existing?.price.toString() ?? "",
    );
    final newCatCtrl = TextEditingController();
    String? selUnit = existing?.unit ?? "Plate";
    String? selCat = existing?.category;
    final stockCtrl = TextEditingController(
      text: existing?.stock.toString() ?? "0",
    );

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: kPanel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.white10),
          ),
          title: Text(
            existing == null ? "NEW_ENTRY" : "EDIT_ENTRY",
            style: GoogleFonts.orbitron(color: kPrimary, fontSize: 16),
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => pickImage(
                      setDialogState,
                      (bytes) => localImage = bytes,
                    ),
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: kBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: localImage == null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo_outlined,
                                  color: Colors.white24,
                                ),
                                Text(
                                  "SELECT_IMAGE",
                                  style: TextStyle(
                                    color: Colors.white24,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: Image.memory(
                                localImage!,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _terminalTextField(
                    codeCtrl,
                    "ITEM_CODE",
                    enabled: existing == null,
                  ),
                  const SizedBox(height: 10),
                  _terminalTextField(nameCtrl, "ITEM_NAME"),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    dropdownColor: kPanel,
                    value: selCat,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDecoration("CATEGORY"),
                    items:
                        categories
                            .where((c) => c != "All")
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList() +
                        [
                          const DropdownMenuItem(
                            value: "NEW",
                            child: Text("+ ADD_NEW"),
                          ),
                        ],
                    onChanged: (v) => setDialogState(() => selCat = v),
                  ),
                  if (selCat == "NEW") ...[
                    const SizedBox(height: 10),
                    _terminalTextField(newCatCtrl, "NEW_CATEGORY_NAME"),
                  ],
                  const SizedBox(height: 10),
                  _terminalTextField(rateCtrl, "PRICE_UNIT", isNumber: true),
                  const SizedBox(height: 10),
                  _terminalTextField(stockCtrl, "STOCK_QTY", isNumber: true),
                ],
              ),
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () => _confirmDeleteProduct(existing),
                child: const Text("DELETE", style: TextStyle(color: kDanger)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "CANCEL",
                style: TextStyle(color: Colors.white24),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
              onPressed: () {
                final finalCat = selCat == "NEW" ? newCatCtrl.text : selCat;
                if (codeCtrl.text.isEmpty ||
                    nameCtrl.text.isEmpty ||
                    finalCat == null)
                  return;
                final product = Product(
                  code: codeCtrl.text,
                  name: nameCtrl.text,
                  category: finalCat,
                  stock: int.tryParse(stockCtrl.text) ?? 0,

                  unit: selUnit!,
                  price: double.tryParse(rateCtrl.text) ?? 0.0,
                  imageBytes: localImage,
                );
                _addOrUpdateProduct(product, existing: existing);
                Navigator.pop(context);
              },
              child: const Text(
                "SAVE",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _terminalTextField(
    TextEditingController ctrl,
    String label, {
    bool enabled = true,
    bool isNumber = false,
  }) {
    return TextField(
      controller: ctrl,
      enabled: enabled,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: _inputDecoration(label),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white24, fontSize: 10),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white10),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: kPrimary),
      ),
      filled: true,
      fillColor: kBg.withOpacity(0.5),
    );
  }

  Future<void> pickImage(
    StateSetter setDialogState,
    void Function(Uint8List bytes) onPicked,
  ) async {
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (file != null) {
      final bytes = await file.readAsBytes();
      setDialogState(() => onPicked(bytes));
    }
  }
}

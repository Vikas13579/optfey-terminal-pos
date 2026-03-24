import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  int _selectedTab = 0; // 0:Summary, 1:Sales List, 2:GST Tax
  String _dateFilter = "DAILY"; // DAILY, WEEKLY, MONTHLY, YEARLY

  // -------------------------------------------------------------------------
  // 1. CALCULATION LOGIC
  // -------------------------------------------------------------------------
  Map<String, dynamic> _calculateLiveStats() {
    final ordersBox = Hive.box('ordersBox');
    final now = DateTime.now();

    double totalRevenue = 0, cgstTotal = 0, sgstTotal = 0;
    double cash = 0, upi = 0, card = 0;
    int totalUnitsSold = 0;
    Map<String, int> productSales = {};

    for (var order in ordersBox.values) {
      dynamic rawDate = order['dateTime'];
      DateTime orderDate;

      if (rawDate is DateTime) {
        orderDate = rawDate;
      } else if (rawDate is String) {
        try {
          orderDate = DateFormat("dd MMM yyyy, hh:mm a").parse(rawDate);
        } catch (e) {
          orderDate = now;
        }
      } else {
        orderDate = now;
      }

      bool include = false;
      if (_dateFilter == "DAILY" && DateFormat('yMd').format(orderDate) == DateFormat('yMd').format(now)) include = true;
      if (_dateFilter == "WEEKLY" && now.difference(orderDate).inDays <= 7) include = true;
      if (_dateFilter == "MONTHLY" && orderDate.month == now.month && orderDate.year == now.year) include = true;
      if (_dateFilter == "YEARLY" && orderDate.year == now.year) include = true;

      if (!include) continue;

      double total = (order['total'] ?? 0).toDouble();
      totalRevenue += total;
      cgstTotal += (order['cgst'] ?? 0).toDouble();
      sgstTotal += (order['sgst'] ?? 0).toDouble();

      String mode = (order['paymentMode'] ?? 'CASH').toString().toUpperCase();
      if (mode.contains('CASH')) cash += total;
      else if (mode.contains('UPI')) upi += total;
      else if (mode.contains('CARD')) card += total;

      List items = order['items'] ?? [];
      for (var item in items) {
        final parts = item.toString().split(' x ');
        if (parts.length == 2) {
          String name = parts[0];
          int qty = int.tryParse(parts[1]) ?? 0;
          totalUnitsSold += qty;
          productSales[name] = (productSales[name] ?? 0) + qty;
        }
      }
    }

    var topItems = productSales.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return {
      'revenue': totalRevenue,
      'cgst': cgstTotal,
      'sgst': sgstTotal,
      'taxable': totalRevenue - cgstTotal - sgstTotal,
      'cash': cash,
      'upi': upi,
      'card': card,
      'topItems': topItems.take(5).toList(),
      'totalOrders': ordersBox.length,
      'totalUnits': totalUnitsSold,
    };
  }

  // -------------------------------------------------------------------------
  // 2. PDF EXPORT (Matches your requested style)
  // -------------------------------------------------------------------------
  Future<void> _generatePdfReport(Map stats, String filterLabel) async {
    final pdf = pw.Document();
    final box = Hive.box('ordersBox');
    final now = DateTime.now();

    final List filteredOrders = box.values.where((order) {
      dynamic rawDate = order['dateTime'];
      DateTime orderDate;
      if (rawDate is DateTime) orderDate = rawDate;
      else if (rawDate is String) {
        try { orderDate = DateFormat("dd MMM yyyy, hh:mm a").parse(rawDate); }
        catch (e) { orderDate = now; }
      } else { orderDate = now; }

      if (filterLabel == "DAILY" && DateFormat('yMd').format(orderDate) == DateFormat('yMd').format(now)) return true;
      if (filterLabel == "WEEKLY" && now.difference(orderDate).inDays <= 7) return true;
      if (filterLabel == "MONTHLY" && orderDate.month == now.month && orderDate.year == now.year) return true;
      if (filterLabel == "YEARLY" && orderDate.year == now.year) return true;
      return false;
    }).toList();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "BUSINESS SALES REPORT ($filterLabel)",
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
              ),
              pw.Text("Report Date: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}"),
              pw.Divider(thickness: 2, color: PdfColors.blue900),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _pdfSummaryBox("TOTAL REVENUE", "Rs. ${stats['revenue'].toInt()}"),
                  _pdfSummaryBox("TOTAL ORDERS", "${filteredOrders.length}"),
                  _pdfSummaryBox("TOTAL TAX", "Rs. ${(stats['cgst'] + stats['sgst']).toInt()}"),
                ],
              ),
              pw.SizedBox(height: 30),
              pw.Text("ITEMIZED SALES LIST", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: ['Order ID', 'Date', 'Total Amount'],
                data: filteredOrders.map((o) => [
                  o['orderId']?.toString() ?? 'N/A',
                  o['dateTime']?.toString() ?? 'N/A',
                  "Rs. ${o['total']}",
                ]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
              ),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'Report_${filterLabel}_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  pw.Widget _pdfSummaryBox(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
        pw.Text(value, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // 3. UI BUILDER
  // -------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box('ordersBox').listenable(),
      builder: (context, Box box, _) {
        final stats = _calculateLiveStats();
        return Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          appBar: AppBar(
            title: const Text("Business Analytics", style: TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: const Color(0xFF1E3A8A),
            elevation: 0,
            centerTitle: true,
            actions: [
              IconButton(
                  icon: const Icon(Icons.picture_as_pdf),
                  onPressed: () => _generatePdfReport(stats, _dateFilter)
              ),
            ],
          ),
          body: Column(
            children: [
              _buildDateFilterToggle(),
              _buildReportTypeToggle(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _buildBodyContent(stats),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ... (Include your _buildDateFilterToggle, _buildReportTypeToggle, _buildBodyContent and other UI helpers here)

  Widget _buildDateFilterToggle() {
    return Container(
      height: 45,
      margin: const EdgeInsets.fromLTRB(20, 15, 20, 5),
      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: ["DAILY", "WEEKLY", "MONTHLY", "YEARLY"].map((e) {
          bool isSel = _dateFilter == e;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _dateFilter = e),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(color: isSel ? Colors.orange : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                child: Text(e, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isSel ? Colors.white : Colors.black54)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildReportTypeToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          _tabItem(0, "Summary"),
          _tabItem(1, "Top Items"),
          _tabItem(2, "Tax/GST"),
        ],
      ),
    );
  }

  Widget _tabItem(int index, String label) {
    bool isSel = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: isSel ? const Color(0xFF1E3A8A) : Colors.transparent, borderRadius: BorderRadius.circular(10)),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isSel ? Colors.white : Colors.grey)),
        ),
      ),
    );
  }

  Widget _buildBodyContent(Map stats) {
    switch (_selectedTab) {
      case 0:
        return Column(key: const ValueKey(0), children: [
          _buildSummaryGrid(stats),
          const SizedBox(height: 20),
          _buildPaymentBreakdown(stats),
        ]);
      case 1:
        return _buildTopItemsCard(stats['topItems']);
      case 2:
        return _buildGSTCard(stats);
      default:
        return const SizedBox();
    }
  }

  Widget _buildSummaryGrid(Map stats) {
    return Column(
      children: [
        Row(children: [
          _miniCard("REVENUE", "₹${stats['revenue'].toStringAsFixed(2)}", Colors.green, Icons.analytics),
          const SizedBox(width: 15),
          _miniCard("CASH", "₹${stats['cash'].toStringAsFixed(2)}", Colors.blue, Icons.account_balance_wallet),
        ]),
        const SizedBox(height: 15),
        Row(children: [
          _miniCard("UPI/DIGITAL", "₹${(stats['upi'] + stats['card']).toStringAsFixed(2)}", Colors.purple, Icons.qr_code_2),
          const SizedBox(width: 15),
          _miniCard("UNITS SOLD", "${stats['totalUnits']}", Colors.orange, Icons.shopping_bag),
        ]),
      ],
    );
  }

  Widget _miniCard(String title, String val, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border(left: BorderSide(color: color, width: 4))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color.withOpacity(0.6)),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
            Text(val, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentBreakdown(Map stats) {
    double total = stats['revenue'] == 0 ? 1 : stats['revenue'];
    return _cardWrapper(
      title: "Payment Mode Split",
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _circleProgress("CASH", stats['cash'] / total, Colors.blue),
              _circleProgress("UPI", stats['upi'] / total, Colors.purple),
              _circleProgress("CARD", stats['card'] / total, Colors.orange),
            ],
          ),
          const SizedBox(height: 20),
          _infoRow("Total Orders Found", "${stats['totalOrders']}"),
        ],
      ),
    );
  }

  Widget _circleProgress(String label, double pct, Color color) {
    return Column(children: [
      Stack(alignment: Alignment.center, children: [
        SizedBox(height: 55, width: 55, child: CircularProgressIndicator(value: pct, strokeWidth: 5, color: color, backgroundColor: color.withOpacity(0.1))),
        Text("${(pct * 100).toInt()}%", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      ]),
      const SizedBox(height: 8),
      Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _buildGSTCard(Map stats) {
    return _cardWrapper(
      title: "GST Report (5%)",
      child: Column(
        children: [
          _infoRow("Taxable Amount", "₹${stats['taxable'].toStringAsFixed(2)}"),
          _infoRow("CGST (2.5%)", "₹${stats['cgst'].toStringAsFixed(2)}"),
          _infoRow("SGST (2.5%)", "₹${stats['sgst'].toStringAsFixed(2)}"),
          const Divider(height: 30),
          _infoRow("Gross Total", "₹${stats['revenue'].toStringAsFixed(2)}", isBold: true),
        ],
      ),
    );
  }

  Widget _buildTopItemsCard(List topItems) {
    return _cardWrapper(
      title: "Best Selling Menu Items",
      child: topItems.isEmpty
          ? const Center(child: Text("No Sales Data"))
          : ListView.separated(
        shrinkWrap: true,
        itemCount: topItems.length,
        separatorBuilder: (c, i) => const Divider(),
        itemBuilder: (context, index) {
          final item = topItems[index];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.key, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: Text("${item.value} Sold", style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
          );
        },
      ),
    );
  }

  Widget _cardWrapper({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        const SizedBox(height: 20),
        child,
      ]),
    );
  }

  Widget _infoRow(String label, String val, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isBold ? Colors.black : Colors.black54)),
          Text(val, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w600, fontSize: isBold ? 16 : 14)),
        ],
      ),
    );
  }
}
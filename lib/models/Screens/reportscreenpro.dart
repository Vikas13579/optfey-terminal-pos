import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

// COLORS
const kPrimary = Color(0xFF00FFD1);
const kBg = Color(0xFF0D0D0D);
const kPanel = Color(0xFF1A1A1A);

class ReportsScreenPro extends StatefulWidget {
  const ReportsScreenPro({super.key});

  @override
  State<ReportsScreenPro> createState() => _ReportsScreenProState();
}

class _ReportsScreenProState extends State<ReportsScreenPro> {

  String filterType = "TODAY"; // TODAY / ALL / CUSTOM
  DateTime? fromDate;
  DateTime? toDate;

  // ---------------- DATE PICKERS ----------------
  Future<void> pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => fromDate = picked);
  }

  Future<void> pickToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => toDate = picked);
  }

  // ---------------- FILTER ----------------
  bool _isInRange(String dateStr) {
    DateTime? dt;
    try {
      dt = DateTime.parse(dateStr);
    } catch (_) {
      return false;
    }

    if (filterType == "TODAY") {
      final now = DateTime.now();
      return dt.year == now.year &&
          dt.month == now.month &&
          dt.day == now.day;
    }

    if (filterType == "CUSTOM") {
      if (fromDate == null || toDate == null) return false;
      return dt.isAfter(fromDate!.subtract(const Duration(days: 1))) &&
          dt.isBefore(toDate!.add(const Duration(days: 1)));
    }

    return true;
  }

  // ---------------- PDF ----------------
  Future<void> exportPDF(List orders, double revenue) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (c) => pw.Column(
          children: [
            pw.Text("SALES REPORT"),
            pw.Text("Revenue: ₹${revenue.toInt()}"),
          ],
        ),
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: "report.pdf",
    );
  }

  // ---------------- CSV ----------------
  Future<void> exportCSV(List orders) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/report.csv");

    String csv = "OrderID,Date,Total\n";

    for (var o in orders) {
      csv += "${o['orderId']},${o['dateTime']},${o['total']}\n";
    }

    await file.writeAsString(csv);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("CSV saved: ${file.path}")),
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final box = Hive.box('ordersBox');
    final allOrders = box.values.toList();

    final orders = allOrders.where((o) {
      return _isInRange(o['dateTime'] ?? "");
    }).toList();

    double revenue =
    orders.fold(0.0, (s, o) => s + (o['total'] ?? 0));
    double tax = orders.fold(
        0.0,
            (s, o) =>
        s + (o['cgst'] ?? 0) + (o['sgst'] ?? 0));

    int count = orders.length;
    double avg = count > 0 ? revenue / count : 0;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kPanel,
        title: Text(
          "REPORTS",
          style: GoogleFonts.orbitron(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: kPrimary),
            onPressed: () => exportPDF(orders, revenue),
          ),
          IconButton(
            icon: const Icon(Icons.table_chart, color: kPrimary),
            onPressed: () => exportCSV(orders),
          ),
        ],
      ),

      body: Column(
        children: [

          // FILTER BAR
          Container(
            color: kPanel,
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                _filter("TODAY"),
                _filter("ALL"),
                _filter("CUSTOM"),
              ],
            ),
          ),

          // DATE PICKER
          if (filterType == "CUSTOM")
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: pickFromDate,
                  child: Text(
                    fromDate == null
                        ? "FROM"
                        : DateFormat('dd MMM').format(fromDate!),
                  ),
                ),
                TextButton(
                  onPressed: pickToDate,
                  child: Text(
                    toDate == null
                        ? "TO"
                        : DateFormat('dd MMM').format(toDate!),
                  ),
                ),
              ],
            ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [

                Row(
                  children: [
                    Expanded(child: _card("REVENUE", "₹${revenue.toInt()}")),
                    const SizedBox(width: 10),
                    Expanded(child: _card("ORDERS", "$count")),
                    const SizedBox(width: 10),
                    Expanded(child: _card("TAX", "₹${tax.toInt()}")),
                  ],
                ),

                const SizedBox(height: 20),

                _panel(
                  child: Column(
                    children: [
                      _row("AVG ORDER", "₹${avg.toStringAsFixed(2)}"),
                      _row("FILTER", filterType),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                _panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("TOP ITEMS",
                          style: TextStyle(color: Colors.white38)),
                      const SizedBox(height: 10),
                      ..._topItems(orders),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- UI COMPONENTS ----------------

  Widget _filter(String type) {
    bool active = filterType == type;

    return GestureDetector(
      onTap: () => setState(() => filterType = type),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? kPrimary : Colors.transparent,
          border: Border.all(color: kPrimary),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          type,
          style: TextStyle(
            color: active ? Colors.black : kPrimary,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _card(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: kPanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.white38)),
          Text(value,
              style: GoogleFonts.orbitron(
                  color: kPrimary, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: kPanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: child,
    );
  }

  Widget _row(String l, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(l, style: const TextStyle(color: Colors.white38)),
        Text(v, style: const TextStyle(color: Colors.white)),
      ],
    );
  }

  List<Widget> _topItems(List orders) {
    Map<String, int> count = {};

    for (var o in orders) {
      for (var item in o['items']) {
        String name = item['name'] ?? "UNKNOWN";

        int qty = (item['qty'] as num?)?.toInt() ?? 0;

        count[name] = (count[name] ?? 0) + qty;
      }
    }

    var sorted = count.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(5).map((e) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(e.key, style: const TextStyle(color: Colors.white)),
          Text("${e.value}", style: const TextStyle(color: kPrimary)),
        ],
      );
    }).toList();
  }
}
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // Toggle for filtering: true = Today only, false = All Time
  bool _showOnlyToday = true;

  /// Generates the PDF and triggers a direct download
  Future<void> _downloadReport(
    BuildContext context,
    List orders,
    double revenue,
    double tax,
    int count,
  ) async {
    final pdf = pw.Document();
    final String reportType = _showOnlyToday ? "TODAY" : "ALL TIME";

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "BUSINESS SALES REPORT ($reportType)",
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue900,
                ),
              ),
              pw.Text(
                "Report Date: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}",
              ),
              pw.Divider(thickness: 2, color: PdfColors.blue900),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    children: [
                      pw.Text("TOTAL REVENUE"),
                      pw.Text(
                        "Rs. ${revenue.toInt()}",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text("TOTAL ORDERS"),
                      pw.Text(
                        "$count",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text("TOTAL TAX"),
                      pw.Text(
                        "Rs. ${tax.toInt()}",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 30),
              pw.TableHelper.fromTextArray(
                headers: ['Order ID', 'Date', 'Total Amount'],
                data: orders
                    .map(
                      (o) => [
                        o['orderId'].toString(),
                        o['dateTime'].toString(),
                        "Rs. ${o['total']}",
                      ],
                    )
                    .toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.blueGrey800,
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename:
          'Report_${reportType}_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Reports downloaded successfully!"),
          backgroundColor: Color(0xFF5CCB86),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('ordersBox');
    final List allOrders = box.values.toList();
    final String todayString = DateFormat('dd MMM yyyy').format(DateTime.now());

    // --- FILTER LOGIC ---
    final List orders = allOrders.where((o) {
      if (!_showOnlyToday) return true;
      // Checks if the order date string contains today's date
      return o['dateTime'].toString().contains(todayString);
    }).toList();

    double totalRevenue = orders.fold(
      0.0,
      (sum, o) => sum + (o['total'] ?? 0.0),
    );
    double totalCGST = orders.fold(0.0, (sum, o) => sum + (o['cgst'] ?? 0.0));
    double totalSGST = orders.fold(0.0, (sum, o) => sum + (o['sgst'] ?? 0.0));
    int orderCount = orders.length;
    double avgOrder = orderCount > 0 ? totalRevenue / orderCount : 0.0;

    Map<String, int> itemCounts = {};
    for (var order in orders) {
      List items = order['items'] ?? [];
      for (var itemName in items) {
        itemCounts[itemName.toString()] =
            (itemCounts[itemName.toString()] ?? 0) + 1;
      }
    }
    var topFour =
        (itemCounts.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value)))
            .take(4)
            .toList();
    int maxCount = topFour.isNotEmpty ? topFour.first.value : 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          "Business Intelligence",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.print,  color: Theme.of(context).colorScheme.onPrimary),
            onPressed: () => _downloadReport(
              context,
              orders,
              totalRevenue,
              totalCGST + totalSGST,
              orderCount,
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          // 1. Date Range Switcher
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            color: Theme.of(context).colorScheme.primary,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _filterButton(
                  "Today",
                  _showOnlyToday,
                  () => setState(() => _showOnlyToday = true),
                ),
                const SizedBox(width: 10),
                _filterButton(
                  "All Time",
                  !_showOnlyToday,
                  () => setState(() => _showOnlyToday = false),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildTopCard(
                          "REVENUE",
                          "₹${totalRevenue.toInt()}",
                          Icons.account_balance_wallet,
                          Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildTopCard(
                          "ORDERS",
                          "$orderCount",
                          Icons.receipt_long,
                          Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildTopCard(
                          "TAX (GST)",
                          "₹${(totalCGST + totalSGST).toInt()}",
                          Icons.account_balance,
                          Theme.of(context).colorScheme.tertiary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Insights Card
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Performance Insights",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _insightItem(
                              "Avg Order Value",
                              "₹${avgOrder.toStringAsFixed(2)}",
                            ),
                            _insightItem(
                              "Status",
                              _showOnlyToday ? "Live (Today)" : "Historical",
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Top Selling Items Card
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Top Selling Items",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 30),
                        if (topFour.isEmpty)
                           Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                "No data for this period",
                                style: TextStyle(color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.7),
                                ),
                              ),
                            ),
                          )
                        else
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: topFour.map((entry) {
                              double percentage = entry.value / maxCount;
                              return _buildBar(
                                entry.key,
                                percentage,
                                entry.value,
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // UI Helpers
  Widget _filterButton(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onPrimary.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTopCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),

        ],
      ),
    );
  }

  Widget _insightItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style:  TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildBar(String label, double heightPercent, int count) {
    return Column(
      children: [
        Text(
          "$count",
          style:  TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          width: 40,
          height: (100 * heightPercent).clamp(10.0, 100.0),
          decoration:  BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 60,
          child: Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

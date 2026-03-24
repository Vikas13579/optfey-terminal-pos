import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

// 🔥 MATCH DASHBOARD COLORS
const kPrimary = Color(0xFF00FFD1);
const kBg = Color(0xFF0D0D0D);
const kPanel = Color(0xFF1A1A1A);
const kDanger = Color(0xFFFF4D4D);

class RecentOrdersScreenPro extends StatefulWidget {
  const RecentOrdersScreenPro({super.key});

  @override
  State<RecentOrdersScreenPro> createState() =>
      _RecentOrdersScreenProState();
}

class _RecentOrdersScreenProState
    extends State<RecentOrdersScreenPro> {
  final box = Hive.box('ordersBox');

  // 🔥 EXPANSION STATE
  Set<dynamic> expandedItems = {};

  // ---------------- SYNC ----------------
  void markSynced(dynamic key) {
    final order = Map<String, dynamic>.from(box.get(key));
    order['syncStatus'] = 'SYNCED';
    box.put(key, order);
    setState(() {});
  }

  // ---------------- BADGES ----------------
  Widget _statusBadge(String status) {
    Color color;

    switch (status) {
      case 'CANCELLED':
        color = kDanger;
        break;
      case 'HELD':
        color = Colors.orange;
        break;
      default:
        color = kPrimary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontSize: 10),
      ),
    );
  }

  Widget _syncBadge(String status) {
    final isSynced = status == 'SYNCED';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isSynced
            ? kPrimary.withOpacity(0.15)
            : Colors.orange.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: isSynced ? kPrimary : Colors.orange,
          fontSize: 10,
        ),
      ),
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final List keys = box.keys.toList().reversed.toList();

    return Scaffold(
      backgroundColor: kBg,

      appBar: AppBar(
        backgroundColor: kPanel,
        elevation: 0,
        title: Text(
          "RECENT ORDERS",
          style: GoogleFonts.orbitron(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: keys.isEmpty
          ? const Center(
        child: Text(
          "NO TRANSACTIONS",
          style: TextStyle(color: Colors.white38),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: keys.length,
        itemBuilder: (context, index) {
          final key = keys[index];
          final order =
          Map<String, dynamic>.from(box.get(key));
          final status =
              order['status'] ?? 'COMPLETED';

          return _orderCard(order, key, status);
        },
      ),
    );
  }

  // ---------------- ORDER CARD ----------------
  Widget _orderCard(
      Map<String, dynamic> order,
      dynamic key,
      String status,
      ) {
    final isExpanded = expandedItems.contains(key);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: kPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [

          // 🔥 HEADER
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  expandedItems.remove(key);
                } else {
                  expandedItems.add(key);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [

                  // ORDER INFO
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          order['orderId'] ?? "INV-XXXX",
                          style: GoogleFonts.orbitron(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order['dateTime'] ?? "",
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),

                  _statusBadge(status),
                  const SizedBox(width: 6),
                  _syncBadge(order['syncStatus'] ?? 'PENDING'),

                  const SizedBox(width: 10),

                  // TOTAL
                  Text(
                    "₹${_safe(order['total'])}",
                    style: GoogleFonts.orbitron(
                      color: kPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 10),

                  // DROPDOWN ICON
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.white38,
                  ),
                ],
              ),
            ),
          ),

          // 🔥 DETAILS
          if (isExpanded)
            Padding(
              padding:
              const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  const Divider(color: Colors.white10),

                  // STAFF
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "BILLED BY",
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        (order['staff'] ?? "ADMIN")
                            .toString(),
                        style:
                        const TextStyle(color: kPrimary),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimary,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () => markSynced(key),
                    child: const Text("MARK AS SYNCED"),
                  ),

                  const SizedBox(height: 10),

                  // 🔥 CLEAN ITEMS UI
                  ...(order['items'] as List).map((item) {
                    return Padding(
                      padding:
                      const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item['name'] ?? '',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            "x${item['qty']}",
                            style: const TextStyle(
                                color: Colors.white54),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "₹${_safe(item['amount'])}",
                            style: const TextStyle(
                                color: Colors.white),
                          ),
                        ],
                      ),
                    );
                  }),

                  const Divider(color: Colors.white10),

                  _taxRow("SUBTOTAL", order['subtotal']),
                  _taxRow("CGST", order['cgst']),
                  _taxRow("SGST", order['sgst']),

                  const Divider(color: Colors.white10),

                  _taxRow("TOTAL", order['total'], isBold: true),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- SAFE FORMAT ----------------
  String _safe(dynamic value) {
    if (value is num) {
      return value.toStringAsFixed(2);
    }
    return "0.00";
  }

  // ---------------- TAX ROW ----------------
  Widget _taxRow(String label, dynamic value,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.shareTechMono(
              color:
              isBold ? Colors.white : Colors.white38,
              fontWeight:
              isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: 11,
            ),
          ),
          Text(
            "₹${_safe(value)}",
            style: GoogleFonts.orbitron(
              color: Colors.white,
              fontWeight:
              isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 14 : 12,
            ),
          ),
        ],
      ),
    );
  }
}
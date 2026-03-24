

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class RecentOrdersScreen extends StatefulWidget {
  const RecentOrdersScreen({super.key});

  @override
  State<RecentOrdersScreen> createState() => _RecentOrdersScreenState();
}

class _RecentOrdersScreenState extends State<RecentOrdersScreen> {
  final box = Hive.box('ordersBox');


  Widget _syncBadge(String status) {
    final isSynced = status == 'SYNCED';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSynced ? Colors.green : Colors.orange,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }


  void markSynced(dynamic key) {
    final order = Map<String, dynamic>.from(box.get(key));
    order['syncStatus'] = 'SYNCED';
    box.put(key, order);
    setState(() {}); // refresh UI
  }




  Widget _statusBadge(String status) {
    Color color;

    switch (status) {
      case 'CANCELLED':
        color = Colors.red;
        break;
      case 'HELD':
        color = Colors.orange;
        break;
      default:
        color = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final List keys = box.keys.toList().reversed.toList();



    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,

      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: Text(
          "Recent Orders",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ),

      body: keys.isEmpty
          ? Center(
        child: Text(
          "No transactions found",
          style: TextStyle(
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withOpacity(0.6),
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: keys.length,
        itemBuilder: (context, index) {
          final key = keys[index];
          final order = Map<String, dynamic>.from(box.get(key) as Map);
          final status = order['status'] ?? 'COMPLETED';


          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context)
                      .colorScheme
                      .shadow
                      .withOpacity(0.25),
                  blurRadius: 10,
                ),
              ],
            ),

            child: Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),

              child: ExpansionTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.receipt_long,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order['orderId'] ?? "INV-XXXX",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    _statusBadge(order['status']),

                    // _statusBadge(status),   // ✅ HERE

                    const SizedBox(width: 6),
                    _syncBadge(order['syncStatus'] ?? 'PENDING'),


                  ],
                ),






                subtitle: Text(
                  order['dateTime'] ?? "",
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                  ),
                ),

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "₹${(order['total'] ?? 0).toInt()}",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color:
                        Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.7),
                    ),
                  ],
                ),

                children: [




                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const Divider(),

                        /// BILLED BY
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "BILLED BY",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.7),
                                  ),
                                ),
                                Text(
                                  (order['staff'] ?? "ADMIN")
                                      .toString()
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        ElevatedButton(
                          onPressed: () => markSynced(key),
                          child: const Text("MARK AS SYNCED",style: TextStyle(color: Colors.black),),
                        ),

                        /// ITEMS
                        ...(order['items'] as List).map(
                              (item) => Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 2),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 14,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .tertiary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  item.toString().toUpperCase(),
                                  style:
                                  const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        _taxRow("Subtotal", order['subtotal']),
                        _taxRow("CGST (2.5%)", order['cgst']),
                        _taxRow("SGST (2.5%)", order['sgst']),

                        const Divider(),

                        _taxRow(
                          "Grand Total",
                          order['total'],
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _taxRow(String label, dynamic value,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight:
              isBold ? FontWeight.bold : FontWeight.normal,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withOpacity(isBold ? 1 : 0.6),
            ),
          ),
          Text(
            "₹${(value ?? 0).toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight:
              isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

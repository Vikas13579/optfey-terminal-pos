// import 'package:flutter/material.dart';
// import 'package:hive_flutter/hive_flutter.dart';
//
// class HoldOrdersScreen extends StatelessWidget {
//   final Box holdBox = Hive.box('holdOrdersBox');
//
//   HoldOrdersScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pop(context, null);
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF1F5F9), // Matches your dashboard bg
//         appBar: AppBar(
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: () {
//               Navigator.pop(context);
//             },
//           ),
//           title: const Text("Held Orders", style: TextStyle(fontWeight: FontWeight.bold)),
//           centerTitle: true,
//           elevation: 0,
//           backgroundColor: const Color(0xFF1E3A8A), // Dark blue header
//           foregroundColor: Colors.white,
//         ),
//         body: ValueListenableBuilder(
//           valueListenable: holdBox.listenable(),
//           builder: (context, Box box, _) {
//             if (box.isEmpty) {
//               return const Center(child: Text("No Held Orders", style: TextStyle(fontSize: 18)));
//             }
//
//             return GridView.builder(
//               padding: const EdgeInsets.all(20),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 3,
//                 crossAxisSpacing: 10,
//                 mainAxisSpacing: 10,
//                 childAspectRatio: 0.65,
//               ),
//               itemCount: box.length,
//               itemBuilder: (context, index) {
//                 final data = box.getAt(index);
//                 // Assuming "items" is a List of Maps in your data
//                 final List items = data["items"] ?? [];
//
//                 return _buildModernOrderCard(context, data, items);
//               },
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildModernOrderCard(BuildContext context, dynamic data, List items) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // 1. Header (Customer Info)
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Row(
//               children: [
//                 CircleAvatar(
//                   radius: 18,
//                   backgroundColor: const Color(0xFF5F8FC9).withOpacity(0.2),
//                   child: Text(data["customer"]?[0].toUpperCase() ?? "?",
//                       style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold,fontSize: 20)),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         (data["customer"] ?? "Guest").toString().toUpperCase(),
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 20,
//                         ),
//                       ),
//
//                       Text(data["time"] ?? "",
//                           style: const TextStyle(color: Colors.grey, fontSize: 12)),
//                     ],
//                   ),
//                 ),
//                 const Icon(Icons.pause_circle_outline, color: Colors.orange, size: 24),
//               ],
//             ),
//           ),
//           const Divider(height: 1),
//
//           // 2. Body (Item List)
//           Flexible(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//               child: ListView.builder(
//                 itemCount: items.length > 4 ? 4 : items.length,
//                 itemBuilder: (context, i) {
//                   final item = items[i];
//                   return Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 4),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text("• ${item['name']}", style: const TextStyle(fontSize: 18)),
//
//                         Text("x${item['qty']}", style: const TextStyle(color: Colors.blueGrey, fontSize: 15)),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//
//           // 3. Footer (Totals & Action)
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text("₹${data['total']?.toInt() ?? 0}",
//                     style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF22C55E))),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
//                   child: Text("${items.length} Items",
//                       style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 10)),
//                 ),
//               ],
//             ),
//           ),
//
//           GestureDetector(
//             onTap: () => Navigator.pop(context, data),
//             child: Container(
//               height: 45,
//               decoration: const BoxDecoration(
//                 color: Color(0xFF1E3A8A),
//                 borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
//               ),
//               child: const Center(
//                 child: Text("RESUME ORDER",
//                     style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

const kPrimary = Color(0xFF00FFD1);
const kBg = Color(0xFF0D0D0D);
const kPanel = Color(0xFF1A1A1A);
const kDanger = Color(0xFFFF4D4D);

class HoldOrdersScreen extends StatefulWidget {
  const HoldOrdersScreen({super.key});

  @override
  State<HoldOrdersScreen> createState() => _HoldOrdersScreenState();
}

class _HoldOrdersScreenState extends State<HoldOrdersScreen> {
  final Box holdBox = Hive.box('holdOrdersBox');

  String search = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,

      appBar: AppBar(
        backgroundColor: kPanel,
        elevation: 0,
        title: Text(
          "HELD ORDERS",
          style: GoogleFonts.orbitron(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: kPrimary),
      ),

      body: Column(
        children: [

          // 🔍 SEARCH
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              autofocus: true,
              onChanged: (v) => setState(() => search = v.toLowerCase()),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "SEARCH CUSTOMER / TABLE",
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: kPrimary),
                filled: true,
                fillColor: kPanel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),

          Expanded(
            child: ValueListenableBuilder(
              valueListenable: holdBox.listenable(),
              builder: (context, Box box, _) {
                if (box.isEmpty) {
                  return const Center(
                    child: Text(
                      "NO HELD ORDERS",
                      style: TextStyle(color: Colors.white38),
                    ),
                  );
                }

                List dataList = box.values.toList();

                // 🔥 SORT (latest first)
                dataList.sort((a, b) =>
                    (b['time'] ?? '').compareTo(a['time'] ?? ''));

                // 🔥 FILTER
                dataList = dataList.where((d) {
                  String name =
                  (d['customer'] ?? "").toString().toLowerCase();
                  return name.contains(search);
                }).toList();

                return GridView.builder(
                  padding: const EdgeInsets.all(15),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: dataList.length,
                  itemBuilder: (context, index) {
                    final data = dataList[index];
                    return _card(context, data);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- CARD ----------------

  Widget _card(BuildContext context, dynamic data) {
    final List items = data['items'] ?? [];

    String customer =
    (data["customer"] ?? "GUEST").toString().toUpperCase();

    // 🔥 AGE WARNING
    bool isOld = false;
    try {
      final time = data["time"]; // hh:mm a
      if (time != null) {
        final now = DateTime.now();
        final parts = time.split(":");
        int hour = int.parse(parts[0]);
        int min = int.parse(parts[1].split(" ")[0]);

        DateTime orderTime =
        DateTime(now.year, now.month, now.day, hour, min);

        if (now.difference(orderTime).inMinutes > 15) {
          isOld = true;
        }
      }
    } catch (_) {}

    return GestureDetector(
      onTap: () => Navigator.pop(context, data),

      // 🔥 DELETE (LONG PRESS)
      onLongPress: () {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: kPanel,
            title: const Text(
              "DELETE ORDER",
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("CANCEL"),
              ),
              ElevatedButton(
                style:
                ElevatedButton.styleFrom(backgroundColor: kDanger),
                onPressed: () {
                  holdBox.delete(data['holdId']);
                  Navigator.pop(context);
                },
                child: const Text("DELETE"),
              )
            ],
          ),
        );
      },

      child: Container(
        decoration: BoxDecoration(
          color: kPanel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isOld ? Colors.orange : Colors.white10,
          ),
        ),

        child: Column(
          children: [

            // HEADER
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: kPrimary.withOpacity(0.2),
                    child: Text(
                      customer.isNotEmpty ? customer[0] : "?",
                      style: const TextStyle(color: kPrimary),
                    ),
                  ),
                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      customer,
                      style: GoogleFonts.orbitron(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  if (isOld)
                    const Icon(Icons.warning,
                        color: Colors.orange, size: 16),
                ],
              ),
            ),

            const Divider(color: Colors.white10, height: 1),

            // ITEMS
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: items.take(3).map<Widget>((item) {
                    String name =
                        item['name']?.toString() ?? "ITEM";
                    int qty =
                        (item['qty'] as num?)?.toInt() ?? 0;

                    return Text(
                      "$name x$qty",
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                      ),
                      overflow: TextOverflow.ellipsis,
                    );
                  }).toList(),
                ),
              ),
            ),

            // FOOTER
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "₹${(data['total'] as num?)?.toInt() ?? 0}",
                    style: const TextStyle(color: kPrimary),
                  ),
                  Text(
                    "${items.length} items",
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
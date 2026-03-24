// import 'package:flutter/material.dart';
//
// void main() {
//   runApp(const PosApp());
// }
//
// class PosApp extends StatelessWidget {
//   const PosApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Hotel POS System',
//       theme: ThemeData(
//         scaffoldBackgroundColor: const Color(0xFFF3F5F7),
//         fontFamily: "Roboto",
//       ),
//       // Starts with Registration Screen
//       home: const RegisterScreen(),
//     );
//   }
// }
//
// //////////////////////////////////////////////////////////////
// /// 1. REGISTRATION SCREEN (Simple: Name, Email, Password)
// //////////////////////////////////////////////////////////////
// class RegisterScreen extends StatelessWidget {
//   const RegisterScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Container(
//           width: 380,
//           padding: const EdgeInsets.all(32),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15)],
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text(
//                 "Staff Registration",
//                 style: TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF5F8FC9)
//                 ),
//               ),
//               const SizedBox(height: 30),
//               _buildTextField("Full Name", Icons.person_outline),
//               const SizedBox(height: 16),
//               _buildTextField("Email Address", Icons.email_outlined),
//               const SizedBox(height: 16),
//               _buildTextField("Password", Icons.lock_outline, isObscure: true),
//               const SizedBox(height: 30),
//               SizedBox(
//                 width: double.infinity,
//                 height: 55,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF4CAF50),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                   ),
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (context) => const PosHomeScreen()),
//                     );
//                   },
//                   child: const Text("REGISTER & LOGIN",
//                       style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField(String label, IconData icon, {bool isObscure = false}) {
//     return TextField(
//       obscureText: isObscure,
//       decoration: InputDecoration(
//         prefixIcon: Icon(icon, color: Colors.grey),
//         labelText: label,
//         filled: true,
//         fillColor: const Color(0xFFF9FAFB),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide.none,
//         ),
//       ),
//     );
//   }
// }
//
// //////////////////////////////////////////////////////////////
// /// 2. MAIN POS DASHBOARD
// //////////////////////////////////////////////////////////////
// class PosHomeScreen extends StatefulWidget {
//   const PosHomeScreen({super.key});
//
//   @override
//   State<PosHomeScreen> createState() => _PosHomeScreenState();
// }
//
// class _PosHomeScreenState extends State<PosHomeScreen> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       key: _scaffoldKey,
//       drawer: const CustomDrawerMenu(),
//       body: Column(
//         children: [
//           // Header Bar
//           Container(
//             height: 60,
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             color: const Color(0xFF5F8FC9),
//             child: Row(
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.menu, color: Colors.white),
//                   onPressed: () => _scaffoldKey.currentState?.openDrawer(),
//                 ),
//                 const SizedBox(width: 10),
//                 const Text(
//                   "Monday, January 26, 2026 at 1:07 PM",
//                   style: TextStyle(color: Colors.white, fontSize: 14),
//                 ),
//               ],
//             ),
//           ),
//           // Main Body Content
//           Expanded(
//             child: Row(
//               children: const [
//                 Expanded(flex: 7, child: ProductGrid()),
//                 VerticalDivider(width: 1, thickness: 1, color: Colors.black12),
//                 Expanded(flex: 3, child: OrderSummaryPanel()),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// //////////////////////////////////////////////////////////////
// /// 3. FLOATING DRAWER (Matches Image Menu)
// //////////////////////////////////////////////////////////////
// class CustomDrawerMenu extends StatelessWidget {
//   const CustomDrawerMenu({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       backgroundColor: Colors.transparent,
//       elevation: 0,
//       child: Container(
//         margin: const EdgeInsets.fromLTRB(15, 70, 15, 20),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(15),
//           boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 20)],
//         ),
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(20.0),
//               child: Row(
//                 children: [
//                   const Text("MENU", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
//                   const Spacer(),
//                   const Icon(Icons.account_circle, color: Color(0xFF5F8FC9)),
//                   const SizedBox(width: 8),
//                   const Text("John Smith", style: TextStyle(fontSize: 13, color: Colors.grey)),
//                 ],
//               ),
//             ),
//             const Divider(height: 1),
//             Expanded(
//               child: ListView(
//                 padding: EdgeInsets.zero,
//                 children: [
//                   _drawerItem(Icons.dashboard_outlined, "Dashboard"),
//                   _drawerItem(Icons.add_shopping_cart, "New Order"),
//                   _drawerItem(Icons.pause_circle_outline, "Parked Orders"),
//                   _drawerItem(Icons.assessment_outlined, "Reports"),
//                   _drawerItem(Icons.inventory_2_outlined, "Inventory"),
//                   _drawerItem(Icons.people_outline, "Manage Staff"),
//                   _drawerItem(Icons.settings_outlined, "Settings"),
//                 ],
//               ),
//             ),
//             const Divider(),
//             _drawerItem(Icons.logout, "Log Out", isRed: true),
//             const SizedBox(height: 10),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _drawerItem(IconData icon, String title, {bool isRed = false}) {
//     return ListTile(
//       leading: Icon(icon, color: isRed ? Colors.redAccent : Colors.grey[700]),
//       title: Text(title, style: TextStyle(color: isRed ? Colors.redAccent : Colors.black87)),
//       onTap: () {},
//     );
//   }
// }
//
// //////////////////////////////////////////////////////////////
// /// 4. PRODUCT GRID
// //////////////////////////////////////////////////////////////
// class ProductGrid extends StatelessWidget {
//   const ProductGrid({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final List<Map<String, dynamic>> items = [
//       {"name": "COFFEE", "icon": Icons.coffee_outlined},
//       {"name": "BURGER", "icon": Icons.lunch_dining_outlined},
//       {"name": "SALAD", "icon": Icons.eco_outlined},
//       {"name": "PASTRY", "icon": Icons.cake_outlined},
//       {"name": "SMOOTHIE", "icon": Icons.blender_outlined},
//       {"name": "DRINK", "icon": Icons.local_drink_outlined},
//     ];
//
//     return GridView.builder(
//       padding: const EdgeInsets.all(25),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 3,
//           crossAxisSpacing: 20,
//           mainAxisSpacing: 20,
//           childAspectRatio: 1.1
//       ),
//       itemCount: items.length,
//       itemBuilder: (context, index) {
//         return Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(items[index]["icon"], size: 45, color: Colors.grey[400]),
//               const SizedBox(height: 12),
//               Text(
//                 items[index]["name"],
//                 style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
//
// //////////////////////////////////////////////////////////////
// /// 5. ORDER SUMMARY PANEL (Scrollable Fix)
// //////////////////////////////////////////////////////////////
// class OrderSummaryPanel extends StatelessWidget {
//   const OrderSummaryPanel({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(24),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text("Order Total:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 20),
//
//           // Scrollable area for items
//           Expanded(
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   _orderRow("2 x COFFEE", "7.00"),
//                   _orderRow("1 x BURGER", "12.00"),
//                   _orderRow("1 x SALAD", "10.50"),
//                 ],
//               ),
//             ),
//           ),
//
//           const Divider(height: 30),
//           _orderRow("Subtotal", "29.50"),
//           _orderRow("Tax (8%)", "2.36"),
//           const SizedBox(height: 15),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: const [
//               Text("TOTAL:", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
//               Text("\$31.86", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
//             ],
//           ),
//           const SizedBox(height: 25),
//           SizedBox(
//             width: double.infinity,
//             height: 60,
//             child: ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF4CAF50),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               ),
//               onPressed: () {},
//               child: const Text("CHARGE \$31.86",
//                   style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _orderRow(String label, String price) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(color: Colors.black87, fontSize: 15)),
//           Text("\$$price", style: const TextStyle(fontWeight: FontWeight.w500)),
//         ],
//       ),
//     );
//   }
// }
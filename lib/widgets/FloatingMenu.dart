// import 'package:flutter/material.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import '../models/Screens/RecentOrderScreen.dart';
// import '../models/Screens/report_screen.dart';
// import '../models/Screens/login_screen.dart';
//
// class FloatingMenu extends StatefulWidget {
//   final String? staffName;
//   final VoidCallback onAddItem;
//   final VoidCallback onThemeChanged;
//
//   const FloatingMenu({
//     super.key,
//     required this.staffName,
//     required this.onAddItem,
//     required this.onThemeChanged,
//   });
//
//   @override
//   State<FloatingMenu> createState() => _FloatingMenuState();
// }
//
// class _FloatingMenuState extends State<FloatingMenu> {
//   // --- SETTINGS DIALOG (Edit Hotel Profile) ---
//   void _showSettingsDialog(BuildContext context) {
//     final authBox = Hive.box('authBox');
//
//     // Pre-fill controllers with data from Hive
//     final nameCtrl = TextEditingController(
//       text: authBox.get('vendorName') ?? "Hotel Name",
//     );
//     final addressCtrl = TextEditingController(
//       text: authBox.get('address') ?? "",
//     );
//     final tinCtrl = TextEditingController(text: authBox.get('tin') ?? "");
//     final taxCtrl = TextEditingController(text: authBox.get('taxNo') ?? "");
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text("Store Profile Settings"),
//         content: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: nameCtrl,
//                 decoration: const InputDecoration(
//                   labelText: "Hotel/Store Name",
//                 ),
//               ),
//               const SizedBox(height: 10),
//               TextField(
//                 controller: addressCtrl,
//                 decoration: const InputDecoration(
//                   labelText: "Address (Bypass Road, etc.)",
//                 ),
//               ),
//               const SizedBox(height: 10),
//               TextField(
//                 controller: tinCtrl,
//                 decoration: const InputDecoration(labelText: "TIN Number"),
//               ),
//               const SizedBox(height: 10),
//               TextField(
//                 controller: taxCtrl,
//                 decoration: const InputDecoration(labelText: "S.Tax Number"),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("CANCEL"),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF5F8FC9),
//             ),
//             onPressed: () async {
//               await authBox.put('vendorName', nameCtrl.text);
//               await authBox.put('address', addressCtrl.text);
//               await authBox.put('tin', tinCtrl.text);
//               await authBox.put('taxNo', taxCtrl.text);
//
//               Navigator.pop(context);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("Profile Updated Successfully!")),
//               );
//             },
//             child:  Text("SAVE", style: TextStyle(color: Theme.of(context).cardColor
//             )),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showLogoutDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text("Logout"),
//         content: const Text("Are you sure you want to logout?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("NO"),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
//             onPressed: () {
//               Hive.box('authBox').put('isLoggedIn', false);
//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(
//                   builder: (c) =>
//                       LoginScreen(onThemeChanged: widget.onThemeChanged),
//                 ),
//                 (route) => false,
//               );
//             },
//             child:  Text("YES", style: TextStyle(color: Theme.of(context).cardColor
//             )),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       backgroundColor: Colors.transparent,
//       child: Container(
//         margin: const EdgeInsets.fromLTRB(15, 60, 15, 20),
//         decoration: BoxDecoration(
//             color: Theme.of(context).cardColor,
//           borderRadius: BorderRadius.circular(25),
//           boxShadow: [
//             BoxShadow(
//               color: Theme.of(context)
//                   .colorScheme
//                   .shadow
//                   .withOpacity(0.25),
//               blurRadius: 20,
//             )
//           ],
//         ),
//         child: Column(
//           children: [
//             // Clickable Header to open Settings
//             InkWell(
//               onTap: () => _showSettingsDialog(context),
//               child: Container(
//                 padding: const EdgeInsets.all(30),
//                 decoration: const BoxDecoration(
//                   color: Color(0xFF5F8FC9),
//                   borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//                 ),
//                 child: Row(
//                   children: [
//                      CircleAvatar(
//                        backgroundColor:
//                        Theme.of(context)
//                            .colorScheme
//                            .onSurface
//                            .withOpacity(0.15),
//                       child: Icon(Icons.person, color: Theme.of(context).cardColor,),
//                     ),
//                     const SizedBox(width: 15),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             widget.staffName ?? "User",
//                             style:  TextStyle(
//                               color: Theme.of(context).cardColor,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                            Text(
//                             "Edit Profile & Tax Info",
//                             style: TextStyle(
//                               color: Theme.of(context)
//                                   .colorScheme
//                                   .onSurface
//                                   .withOpacity(0.7),
//                               fontSize: 10,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                      Icon(Icons.settings, color: Theme.of(context)
//                         .colorScheme
//                         .onSurface
//                         .withOpacity(0.7)
//                         , size: 20),
//                   ],
//                 ),
//               ),
//             ),
//             _buildListTile(
//               context,
//               Icons.history,
//               "Recent Orders",
//               Colors.orange,
//               const RecentOrdersScreen(),
//             ),
//             _buildListTile(
//               context,
//               Icons.analytics_outlined,
//               "Business Reports",
//               Colors.deepPurpleAccent,
//               const ReportsScreen(),
//             ),
//             ListTile(
//               leading: const Icon(Icons.add_circle_outline, color: Colors.blue),
//               title: const Text("Add New Item"),
//               onTap: () {
//                 Navigator.pop(context);
//                 widget.onAddItem();
//               },
//             ),
//
//             SwitchListTile(
//               secondary: const Icon(Icons.dark_mode),
//               title: const Text("Dark Mode"),
//               value: Hive.box(
//                 'settingsBox',
//               ).get('darkMode', defaultValue: false),
//               onChanged: (val) {
//                 Hive.box('settingsBox').put('darkMode', val);
//                 Navigator.pop(context);
//                 widget.onThemeChanged();
//               },
//             ),
//
//             ListTile(
//               leading: const Icon(
//                 Icons.settings_suggest,
//                 color: Colors.blueGrey,
//               ),
//               title: const Text("Profile Settings"),
//               onTap: () {
//                 Navigator.pop(context);
//                 _showSettingsDialog(context);
//               },
//             ),
//             const Spacer(),
//             ListTile(
//               leading: const Icon(
//                 Icons.power_settings_new,
//                 color: Colors.redAccent,
//               ),
//               title: const Text(
//                 "LOGOUT",
//                 style: TextStyle(
//                   color: Colors.redAccent,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               onTap: () => _showLogoutDialog(context),
//             ),
//             const SizedBox(height: 15),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildListTile(
//     BuildContext context,
//     IconData icon,
//     String title,
//     Color color,
//     Widget target,
//   ) {
//     return ListTile(
//       leading: Icon(icon, color: color),
//       title: Text(title),
//       onTap: () {
//         Navigator.pop(context);
//         Navigator.push(context, MaterialPageRoute(builder: (c) => target));
//       },
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:hive_flutter/hive_flutter.dart';
//
// import '../models/Screens/RecentOrderScreen.dart';
// import '../models/Screens/report_screen.dart';
// import '../models/Screens/login_screen.dart';
// import '../models/Screens/salesreportscreen.dart';
//
// class FloatingMenu extends StatefulWidget {
//   final String? staffName;
//   final VoidCallback onAddItem;
//   final VoidCallback onThemeChanged;
//   final VoidCallback onShowHoldOrders;
//
//
//   const FloatingMenu({
//     super.key,
//     required this.staffName,
//     required this.onAddItem,
//     required this.onThemeChanged,
//     required this.onShowHoldOrders,
//   });
//
//   @override
//   State<FloatingMenu> createState() => _FloatingMenuState();
// }
//
// class _FloatingMenuState extends State<FloatingMenu> {
//
//   // ---------------- SETTINGS ----------------
//
//   void _showSettingsDialog(BuildContext context) {
//     final authBox = Hive.box('authBox');
//
//     final nameCtrl =
//     TextEditingController(text: authBox.get('vendorName') ?? "");
//     final addressCtrl =
//     TextEditingController(text: authBox.get('address') ?? "");
//     final tinCtrl = TextEditingController(text: authBox.get('tin') ?? "");
//     final taxCtrl = TextEditingController(text: authBox.get('taxNo') ?? "");
//
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text("Store Profile Settings"),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: nameCtrl,
//               decoration: const InputDecoration(labelText: "Hotel/Store Name"),
//             ),
//             const SizedBox(height: 10),
//             TextField(
//               controller: addressCtrl,
//               decoration: const InputDecoration(labelText: "Address"),
//             ),
//             const SizedBox(height: 10),
//             TextField(
//               controller: tinCtrl,
//               decoration: const InputDecoration(labelText: "TIN Number"),
//             ),
//             const SizedBox(height: 10),
//             TextField(
//               controller: taxCtrl,
//               decoration: const InputDecoration(labelText: "S.Tax Number"),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("CANCEL"),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor:
//               Theme.of(context).colorScheme.primaryContainer,
//             ),
//             onPressed: () async {
//               await authBox.put('vendorName', nameCtrl.text);
//               await authBox.put('address', addressCtrl.text);
//               await authBox.put('tin', tinCtrl.text);
//               await authBox.put('taxNo', taxCtrl.text);
//
//               Navigator.pop(context);
//             },
//             child: Text(
//               "SAVE",
//               style: TextStyle(
//                 color: Theme.of(context)
//                     .colorScheme
//                     .onPrimaryContainer,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//
//
//   // ---------------- LOGOUT ----------------
//
//
//   void _showLogoutDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
//         title: const Text("Logout"),
//         content: const Text("Are you sure you want to logout?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("NO"),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Theme.of(context).colorScheme.errorContainer,
//             ),
//
//             onPressed: () {
//               final box = Hive.box('authBox');
//
//               debugPrint("🚪 LOGOUT CLICKED");
//               debugPrint("Before logout isLoggedIn: ${box.get('isLoggedIn')}");
//
//               box.put('isLoggedIn', false);
//
//               debugPrint("After logout isLoggedIn: ${box.get('isLoggedIn')}");
//
//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) =>
//                       LoginScreen(onThemeChanged: widget.onThemeChanged),
//                 ),
//                     (route) => false,
//               );
//             },
//
//             // onPressed: () {
//             //   // 1️⃣ Close dialog first
//             //   Navigator.pop(context);
//             //
//             //   // 2️⃣ Update login state
//             //   Hive.box('authBox').put('isLoggedIn', false);
//             //   // or: HiveService.setLoggedIn(false);
//             //
//             //   // 3️⃣ Reset navigation stack
//             //   Navigator.pushAndRemoveUntil(
//             //     context,
//             //     MaterialPageRoute(
//             //       builder: (_) =>
//             //           LoginScreen(onThemeChanged: widget.onThemeChanged),
//             //     ),
//             //         (_) => false,
//             //   );
//             // },
//             child: Text(
//               "YES",
//               style: TextStyle(
//                 color: Theme.of(context).colorScheme.onErrorContainer,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//   // void _showLogoutDialog(BuildContext context) {
//   //   showDialog(
//   //     context: context,
//   //     builder: (context) => AlertDialog(
//   //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//   //       title: const Text("Logout"),
//   //       content: const Text("Are you sure you want to logout?"),
//   //       actions: [
//   //         TextButton(
//   //           onPressed: () => Navigator.pop(context),
//   //           child: const Text("NO"),
//   //         ),
//   //         ElevatedButton(
//   //           style: ElevatedButton.styleFrom(
//   //             backgroundColor:
//   //             Theme.of(context).colorScheme.errorContainer,
//   //           ),
//   //           onPressed: () {
//   //             Hive.box('authBox').put('isLoggedIn', false);
//   //             Navigator.pushAndRemoveUntil(
//   //               context,
//   //               MaterialPageRoute(
//   //                 builder: (c) =>
//   //                     LoginScreen(onThemeChanged: widget.onThemeChanged),
//   //               ),
//   //                   (route) => false,
//   //             );
//   //           },
//   //           child: Text(
//   //             "YES",
//   //             style: TextStyle(
//   //               color:
//   //               Theme.of(context).colorScheme.onErrorContainer,
//   //             ),
//   //           ),
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }
//
//   // ---------------- UI ----------------
//
//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       backgroundColor: Colors.transparent,
//       child: Container(
//         margin: const EdgeInsets.fromLTRB(15, 60, 15, 20),
//         decoration: BoxDecoration(
//           color: Theme.of(context).colorScheme.surface,
//           borderRadius: BorderRadius.circular(25),
//           boxShadow: [
//             BoxShadow(
//               color: Theme.of(context)
//                   .colorScheme
//                   .primary
//                   .withOpacity(0.18),
//               blurRadius: 25,
//               offset: const Offset(0, 10),
//             ),
//           ],
//         ),
//         child: Column(
//           children: [
//
//             // HEADER
//             InkWell(
//               onTap: () => _showSettingsDialog(context),
//               child: Container(
//                 padding: const EdgeInsets.all(30),
//                 decoration: BoxDecoration(
//                   color: Theme.of(context).colorScheme.primary,
//                   borderRadius:
//                   const BorderRadius.vertical(top: Radius.circular(25)),
//                 ),
//                 child: Row(
//                   children: [
//                     CircleAvatar(
//                       backgroundColor: Theme.of(context)
//                           .colorScheme
//                           .onPrimary
//                           .withOpacity(0.2),
//                       child: Icon(
//                         Icons.person,
//                         color: Theme.of(context)
//                             .colorScheme
//                             .onPrimary,
//                       ),
//                     ),
//                     const SizedBox(width: 15),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             widget.staffName ?? "User",
//                             style: TextStyle(
//                               color: Theme.of(context)
//                                   .colorScheme
//                                   .onPrimary,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           Text(
//                             "Edit Profile & Tax Info",
//                             style: TextStyle(
//                               color: Theme.of(context)
//                                   .colorScheme
//                                   .onPrimary
//                                   .withOpacity(0.75),
//                               fontSize: 11,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Icon(
//                       Icons.settings,
//                       color:
//                       Theme.of(context).colorScheme.onPrimary,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             _tile(
//               context,
//               Icons.history,
//               "Recent Orders",
//               const RecentOrdersScreen(),
//             ),
//             _tile(
//               context,
//               Icons.analytics_outlined,
//               "Business Reports",
//               const ReportsScreen(),
//             ),
//
//             ListTile(
//               leading: Icon(
//                 Icons.add_circle_outline,
//                 color: Theme.of(context).colorScheme.primary,
//               ),
//               title: const Text("Add New Item"),
//               onTap: () {
//                 Navigator.pop(context);
//                 widget.onAddItem();
//               },
//             ),
//
//             _tile(
//               context,
//               Icons.pause_circle_filled,
//               "Held Orders",
//               const SizedBox(), // dummy
//               onTapOverride: () {
//                 Navigator.pop(context);
//                 widget.onShowHoldOrders();
//               },
//             ),
//
//
//             _tile(
//               context,
//               Icons.bar_chart_rounded, // Modern icon for GST
//               "GST & Sales Summary",
//               const SalesReportScreen(),
//             ),
//
//
//
//             SwitchListTile(
//               secondary: Icon(
//                 Icons.dark_mode,
//                 color: Theme.of(context).colorScheme.primary,
//               ),
//               title: const Text("Dark Mode"),
//               value: Hive.box('settingsBox')
//                   .get('darkMode', defaultValue: false),
//               onChanged: (val) {
//                 Hive.box('settingsBox').put('darkMode', val);
//                 Navigator.pop(context);
//                 widget.onThemeChanged();
//               },
//             ),
//
//             const Spacer(),
//
//             ListTile(
//               leading: Icon(
//                 Icons.power_settings_new,
//                 color: Theme.of(context).colorScheme.error,
//               ),
//               title: Text(
//                 "LOGOUT",
//                 style: TextStyle(
//                   color: Theme.of(context).colorScheme.error,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               onTap: () => _showLogoutDialog(context),
//             ),
//
//             const SizedBox(height: 15),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ---------------- TILE ----------------
//
//   Widget _tile(
//       BuildContext context,
//       IconData icon,
//       String title,
//       Widget target, {
//         VoidCallback? onTapOverride,
//       }) {
//     return ListTile(
//       leading: Icon(
//         icon,
//         color: Theme.of(context).colorScheme.primary,
//       ),
//       title: Text(title),
//       onTap: () {
//         Navigator.pop(context);
//
//         if (onTapOverride != null) {
//           onTapOverride();
//         } else {
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (c) => target),
//           );
//         }
//       },
//     );
//   }
//
//
//   // Widget _tile(
//   //     BuildContext context,
//   //     IconData icon,
//   //     String title,
//   //     Widget target,
//   //     ) {
//   //   return ListTile(
//   //     leading: Icon(
//   //       icon,
//   //       color: Theme.of(context).colorScheme.primary,
//   //     ),
//   //     title: Text(title),
//   //     onTap: () {
//   //       Navigator.pop(context);
//   //       Navigator.push(
//   //         context,
//   //         MaterialPageRoute(builder: (c) => target),
//   //       );
//   //     },
//   //   );
//   // }
// }

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/Screens/RecentOrderScreen.dart';
import '../models/Screens/recent_order.dart';
import '../models/Screens/report_screen.dart';
import '../models/Screens/login_screen.dart';
import '../models/Screens/reportscreenpro.dart';
import '../models/Screens/salesreportscreen.dart';

// COLORS (MATCH DASHBOARD)
const kPrimary = Color(0xFF00FFD1);
const kBg = Color(0xFF0D0D0D);
const kPanel = Color(0xFF1A1A1A);
const kDanger = Color(0xFFFF4D4D);

class FloatingMenuPro extends StatefulWidget {
  final String? staffName;
  final VoidCallback onAddItem;
  final VoidCallback onThemeChanged;
  final VoidCallback onShowHoldOrders;

  const FloatingMenuPro({
    super.key,
    required this.staffName,
    required this.onAddItem,
    required this.onThemeChanged,
    required this.onShowHoldOrders,
  });

  @override
  State<FloatingMenuPro> createState() => _FloatingMenuProState();
}

class _FloatingMenuProState extends State<FloatingMenuPro> {

  // ---------------- SETTINGS ----------------
  void _showSettingsDialog(BuildContext context) {
    final authBox = Hive.box('authBox');

    final nameCtrl = TextEditingController(text: authBox.get('vendorName') ?? "");
    final addressCtrl = TextEditingController(text: authBox.get('address') ?? "");
    final tinCtrl = TextEditingController(text: authBox.get('tin') ?? "");
    final taxCtrl = TextEditingController(text: authBox.get('taxNo') ?? "");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kPanel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("STORE SETTINGS", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _field(nameCtrl, "Store Name"),
            _field(addressCtrl, "Address"),
            _field(tinCtrl, "TIN"),
            _field(taxCtrl, "Tax No"),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
            onPressed: () async {
              await authBox.put('vendorName', nameCtrl.text);
              await authBox.put('address', addressCtrl.text);
              await authBox.put('tin', tinCtrl.text);
              await authBox.put('taxNo', taxCtrl.text);
              Navigator.pop(context);
            },
            child: const Text("SAVE", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white38),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white10),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: kPrimary),
          ),
        ),
      ),
    );
  }

  // ---------------- LOGOUT ----------------
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kPanel,
        title: const Text("LOGOUT", style: TextStyle(color: Colors.white)),
        content: const Text("Are you sure?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("NO")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kDanger),
            onPressed: () {
              Hive.box('authBox').put('isLoggedIn', false);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => LoginScreen(onThemeChanged: widget.onThemeChanged),
                ),
                    (route) => false,
              );
            },
            child: const Text("YES"),
          )
        ],
      ),
    );
  }

  // ---------------- MAIN UI ----------------
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 300),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(-100 * (1 - value), 0),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Drawer(
        backgroundColor: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.fromLTRB(15, 60, 15, 20),
          decoration: BoxDecoration(
            color: kPanel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: _buildMenuContent(),
        ),
      ),
    );
  }

  // ---------------- MENU CONTENT ----------------
  Widget _buildMenuContent() {
    return Column(
      children: [

        // HEADER
        InkWell(
          onTap: () => _showSettingsDialog(context),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.black,
                  child: Icon(Icons.person, color: kPrimary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.staffName ?? "USER",
                        style: GoogleFonts.orbitron(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "PROFILE SETTINGS",
                        style: GoogleFonts.shareTechMono(
                          color: kPrimary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.settings, color: Colors.white38),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        _tile(Icons.history, "Recent Orders", () {
          _nav(const RecentOrdersScreenPro());
        }),

        _tile(Icons.analytics_outlined, "Business Reports", () {
          _nav(const ReportsScreenPro());
        }),

        _tile(Icons.add, "Add Item", () {
          Navigator.pop(context);
          widget.onAddItem();
        }),

        _tile(Icons.pause_circle, "Held Orders", () {
          Navigator.pop(context);
          widget.onShowHoldOrders();
        }),

        _tile(Icons.bar_chart, "Sales Summary", () {
          _nav(const SalesReportScreen());
        }),

        _darkSwitch(),

        const Spacer(),

        _logout(),
      ],
    );
  }

  // ---------------- HELPERS ----------------

  void _nav(Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _tile(IconData icon, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: kBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Icon(icon, color: kPrimary, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title.toUpperCase(),
                style: GoogleFonts.orbitron(
                  color: Colors.white,
                  fontSize: 11,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 12, color: Colors.white24),
          ],
        ),
      ),
    );
  }

  Widget _darkSwitch() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          const Icon(Icons.dark_mode, color: kPrimary, size: 18),
          const SizedBox(width: 12),
          const Expanded(
            child: Text("DARK MODE", style: TextStyle(color: Colors.white)),
          ),
          Switch(
            value: Hive.box('settingsBox')
                .get('darkMode', defaultValue: false),
            onChanged: (val) {
              Hive.box('settingsBox').put('darkMode', val);
              Navigator.pop(context);
              widget.onThemeChanged();
            },
          ),
        ],
      ),
    );
  }

  Widget _logout() {
    return InkWell(
      onTap: () => _showLogoutDialog(context),
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.power_settings_new, color: Colors.redAccent, size: 18),
            SizedBox(width: 8),
            Text(
              "LOGOUT",
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
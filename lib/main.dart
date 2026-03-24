import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/Screens/Pos_dash.dart';
import 'models/Screens/login_screen.dart';
import 'models/Screens/order_sync_service.dart';
import 'models/Screens/registerscreen.dart';
import 'models/Screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('authBox');
  await Hive.openBox('inventoryBox');
  await Hive.openBox('ordersBox');
  await Hive.openBox('settingsBox');
  await Hive.openBox('invoiceBox');
  await Hive.openBox('holdOrdersBox');

  OrderSyncService.startListening();


  runApp(const HotelPosApp());
}

class HotelPosApp extends StatefulWidget {
  const HotelPosApp({super.key});

  @override
  State<HotelPosApp> createState() => _HotelPosAppState();
}

class _HotelPosAppState extends State<HotelPosApp> {
  bool isDark = Hive.box('settingsBox').get('darkMode', defaultValue: false);

  void toggleTheme() {
    setState(() {
      isDark = !isDark;
      Hive.box('settingsBox').put('darkMode', isDark);
    });
  }

  @override
  Widget build(BuildContext context) {
    // final authBox = Hive.box('authBox');
    //
    // Widget startScreen;
    //
    // if (authBox.get('staffName') == null) {
    //   startScreen = RegisterScreen(onThemeChanged: toggleTheme);
    // } else if (authBox.get('isLoggedIn') == false) {
    //   startScreen = LoginScreen(onThemeChanged: toggleTheme);
    // } else {
    //   startScreen = PosDashboard(onThemeChanged: toggleTheme);
    // }

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5F8FC9),
          brightness: Brightness.light,
        ),

        scaffoldBackgroundColor: const Color(0xFFF3F5F7),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF5F8FC9),
          foregroundColor: Colors.white,
        ),

        textTheme: GoogleFonts.interTextTheme(),
      ),

      /// ---------------- DARK THEME ----------------
      darkTheme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5F8FC9),
          brightness: Brightness.dark,
        ),

        scaffoldBackgroundColor: const Color(0xFF0F1115),

        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF121212)),

        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      ),

      /// ---------------- MODE ----------------
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

      home: SplashScreen(onThemeChanged: toggleTheme),
    );
  }
}

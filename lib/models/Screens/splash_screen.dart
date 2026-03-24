import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:posapp/models/Screens/registerscreen.dart';

import 'Pos_dash.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onThemeChanged;
  const SplashScreen({super.key, required this.onThemeChanged});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _opacity = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _scale = Tween<double>(
      begin: 0.95,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    Timer(const Duration(seconds: 3), _navigateNext);
  }
  void _navigateNext() {
    final authBox = Hive.box('authBox');

    debugPrint("========== SPLASH CHECK ==========");
    debugPrint("staffName   : ${authBox.get('staffName')}");
    debugPrint("isLoggedIn  : ${authBox.get('isLoggedIn')}");
    debugPrint("password   : ${authBox.get('password')}");
    debugPrint("=================================");

    Widget nextScreen;

    if (authBox.get('staffName') == null) {
      debugPrint("➡️ Going to REGISTER");
      nextScreen = RegisterScreen(onThemeChanged: widget.onThemeChanged);
    } else if (authBox.get('isLoggedIn') == false) {
      debugPrint("➡️ Going to LOGIN");
      nextScreen = LoginScreen(onThemeChanged: widget.onThemeChanged);
    } else {
      debugPrint("➡️ Going to POS DASHBOARD");
      nextScreen = PosDashboard(onThemeChanged: widget.onThemeChanged);
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => nextScreen),
    );
  }



  // void _navigateNext() {
  //   final authBox = Hive.box('authBox');
  //   Widget nextScreen;
  //
  //   if (authBox.get('staffName') == null) {
  //     nextScreen = RegisterScreen(onThemeChanged: widget.onThemeChanged);
  //   } else if (authBox.get('isLoggedIn') == false) {
  //     nextScreen = LoginScreen(onThemeChanged: widget.onThemeChanged);
  //   } else {
  //     nextScreen = PosDashboard(onThemeChanged: widget.onThemeChanged);
  //   }
  //
  //   Navigator.pushReplacement(
  //     context,
  //     MaterialPageRoute(builder: (_) => nextScreen),
  //   );
  // }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/splash_bg.png',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),

          // ✅ ANIMATED LOGO + TEXT
          FadeTransition(
            opacity: _opacity,
            child: ScaleTransition(
              scale: _scale,
              child: Align(
                alignment: const Alignment(0, 0.27), // 👈 key line

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                        children: [
                          TextSpan(
                            text: 'Opt',
                            style: TextStyle(color: Colors.white),
                          ),
                          TextSpan(
                            text: 'fey',
                            style: TextStyle(color: Color(0xFF3EC7F5)),
                          ),
                        ],
                      ),
                    ),
                    // const SizedBox(height: 1),
                    const Text(
                      'Intelligent Operations. Universal POS.',
                      style: TextStyle(fontSize: 10, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

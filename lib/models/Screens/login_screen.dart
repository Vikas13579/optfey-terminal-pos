


import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'Pos_dash.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onThemeChanged;

  const LoginScreen({super.key, required this.onThemeChanged});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userController = TextEditingController();
  final _passController = TextEditingController();

  void _login() {
    final box = Hive.box('authBox');

    final savedUser = box.get('staffName');
    final savedPass = box.get('password');

    debugPrint("LOGIN TRY");
    debugPrint("Entered user : ${_userController.text}");
    debugPrint("Saved user   : $savedUser");
    debugPrint("Entered pass : ${_passController.text}");
    debugPrint("Saved pass   : $savedPass");

    if (_userController.text == savedUser &&
        _passController.text == savedPass) {

      box.put('isLoggedIn', true);

      debugPrint("✅ LOGIN SUCCESS");
      debugPrint("isLoggedIn AFTER LOGIN: ${box.get('isLoggedIn')}");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              PosDashboard(onThemeChanged: widget.onThemeChanged),
        ),
      );
    } else {
      debugPrint("❌ LOGIN FAILED");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Incorrect Username or Password")),
      );
    }
  }



  // void _login() {
  //   final box = Hive.box('authBox');
  //
  //   if (_userController.text == box.get('staffName') &&
  //       _passController.text == box.get('password')) {
  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(
  //         builder: (context) =>
  //             PosDashboard(onThemeChanged: widget.onThemeChanged),
  //       ),
  //     );
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Incorrect Username or Password")),
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withOpacity(0.18),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              /// ICON
              Icon(
                Icons.hotel_class,
                size: 60,
                color: Theme.of(context).colorScheme.primary,
              ),

              const SizedBox(height: 20),

              /// TITLE
              Text(
                "Staff Login",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color:
                  Theme.of(context).colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 30),

              /// USERNAME
              TextField(
                controller: _userController,
                decoration: const InputDecoration(
                  labelText: "Username",
                  prefixIcon: Icon(Icons.person),
                ),
              ),

              const SizedBox(height: 15),

              /// PASSWORD
              TextField(
                controller: _passController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  prefixIcon: Icon(Icons.lock),
                ),
              ),

              const SizedBox(height: 30),

              /// LOGIN BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _login,
                  child: Text(
                    "LOGIN",
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onThemeChanged;

  const RegisterScreen({super.key, required this.onThemeChanged});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _vendorController = TextEditingController();


  void _register() {
    if (!_formKey.currentState!.validate()) return;

    final box = Hive.box('authBox');

    box.put('staffName', _nameController.text.trim());
    box.put('email', _emailController.text.trim());
    box.put('password', _passController.text);
    box.put('vendorName', _vendorController.text.trim());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Account Created! Please Login.")),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(onThemeChanged: widget.onThemeChanged),
      ),
    );
  }


  // void _register() {
  //   if (!_formKey.currentState!.validate()) return;
  //
  //   final box = Hive.box('authBox');
  //
  //   box.put('staffName', _nameController.text);
  //   box.put('email', _emailController.text);
  //   box.put('password', _passController.text);
  //   box.put('vendorName', _vendorController.text);
  //   box.put('isLoggedIn', false);
  //
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(content: Text("Account Created! Please Login.")),
  //   );
  //
  //   Navigator.pushReplacement(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) =>
  //           LoginScreen(onThemeChanged: widget.onThemeChanged),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,

      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 420,
            padding: const EdgeInsets.all(35),

            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context)
                      .colorScheme
                      .shadow
                      .withOpacity(0.25),
                  blurRadius: 20,
                ),
              ],
            ),

            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  Icon(
                    Icons.app_registration,
                    size: 50,
                    color: Theme.of(context).colorScheme.primary,
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Vendor Registration",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color:
                      Theme.of(context).colorScheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 25),

                  _buildField(
                    context,
                    _vendorController,
                    "Store / Hotel Name",
                    Icons.storefront,
                    false,
                  ),

                  const SizedBox(height: 15),

                  _buildField(
                    context,
                    _nameController,
                    "Username",
                    Icons.person_outline,
                    false,
                  ),

                  const SizedBox(height: 15),

                  _buildField(
                    context,
                    _emailController,
                    "Email Address",
                    Icons.email_outlined,
                    false,
                  ),

                  const SizedBox(height: 15),

                  _buildField(
                    context,
                    _passController,
                    "Password",
                    Icons.lock_outline,
                    true,
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        Theme.of(context).colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      onPressed: _register,

                      child: Text(
                        "CREATE SYSTEM ACCOUNT",
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------

  Widget _buildField(
      BuildContext context,
      TextEditingController ctrl,
      String label,
      IconData icon,
      bool isPass,
      ) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPass,

      validator: (value) {
        if (value == null || value.isEmpty) {
          return "This field is required";
        }
        if (isPass && value.length < 4) {
          return "Password too short";
        }
        return null;
      },

      decoration: InputDecoration(
        prefixIcon: Icon(icon),

        labelText: label,

        filled: true,

        fillColor: Theme.of(context)
            .colorScheme
            .surfaceVariant,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

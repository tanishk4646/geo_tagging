import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geo_tagging/features/auth/screens/register_screen.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/auth_provider.dart';
import '../../../core/services/tree_provider.dart';
import '../../home/screens/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtl = TextEditingController();
  final _passCtl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _obscurePassword = true;

  late AnimationController _animController;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeInOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailCtl.dispose();
    _passCtl.dispose();
    super.dispose();
  }


  Future<void> _submit() async {
  setState(() {
    _loading = true;
    _error = null;
  });

  final email = _emailCtl.text.trim();
  final pass = _passCtl.text.trim();

  if (email.isEmpty || pass.isEmpty) {
    setState(() {
      _error = "⚠ Please enter email & password";
      _loading = false;
    });
    return;
  }

  try {
    print('🔐 Starting login process for: $email');

    final auth = context.read<AuthProvider>();

    // Use AuthProvider.login so it can send real device_id / device_name
    final success = await auth.login(email, pass);

    if (!success) {
      setState(() =>
          _error = "❌ Login failed. Please check your credentials.");
      return;
    }

    // Tokens are already stored by AuthProvider.setToken inside login.
    // Optionally sync trees using the stored token.
    print('🌳 Syncing trees from server after login...');
    await context.read<TreeProvider>().syncTreesFromServer();
    print('🌳 Synced trees from server after login');

    if (mounted) {
      final userEmail = auth.user?.email ?? email;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Text("✅ Welcome back, $userEmail!"),
            ],
          ),
          backgroundColor: const Color(0xFF4CAF50),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ClearModernHomeScreen()),
      );
    }
  } catch (e) {
    print('💥 Login exception: $e');
    String userFriendlyError;
    if (e.toString().contains('SocketException') ||
        e.toString().contains('TimeoutException')) {
      userFriendlyError = "❌ Network error. Check your internet connection.";
    } else {
      userFriendlyError = "❌ Connection error. Please try again.";
    }
    setState(() => _error = userFriendlyError);
  } finally {
    if (mounted) {
      setState(() => _loading = false);
    }
  }
}






  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Stack(
        children: [
          // Updated Gradient background with scheme colors
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeIn,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.shade900.withOpacity(0.15),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome Back 🌱",
                          style: GoogleFonts.poppins(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF2E7D32),
                            shadows: [
                              Shadow(
                                offset: const Offset(2, 2),
                                blurRadius: 4,
                                color: Colors.green.shade900.withOpacity(0.4),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Login to continue managing trees",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            color: Colors.green.shade700,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Email input
                        _buildTextField(
                          controller: _emailCtl,
                          hintText: "Email",
                          prefixIcon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 24),

                        // Password input with toggle
                        _buildTextField(
                          controller: _passCtl,
                          hintText: "Password",
                          prefixIcon: Icons.lock,
                          isPassword: true,
                          obscureText: _obscurePassword,
                          togglePasswordVisibility: () => setState(() {
                            _obscurePassword = !_obscurePassword;
                          }),
                        ),
                        const SizedBox(height: 16),

                        // Error message with consistent error red
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 375),
                          child: _error != null
                              ? Padding(
                                  key: ValueKey(_error),
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Text(
                                    _error!,
                                    style: const TextStyle(
                                      color: Color(0xFFD32F2F),
                                      fontSize: 14,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),

                        // Login button with accent yellow hover glow
                        SizedBox(
                          width: size.width,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFBC02D),
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 12,
                              shadowColor:
                                  const Color(0xFFFBC02D).withOpacity(0.7),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    height: 26,
                                    width: 26,
                                    child: CircularProgressIndicator(
                                      color: Color(0xFF2E7D32),
                                      strokeWidth: 3.2,
                                    ),
                                  )
                                : Text(
                                    "Login",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: const Color(0xFF2E7D32),
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Signup link with consistent greens
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              Text(
                                "Don't have an account? ",
                                style: GoogleFonts.poppins(
                                  color: Colors.green.shade700,
                                  fontSize: 14,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => const SignupScreen()),
                                  );
                                },
                                child: Text(
                                  "Sign Up",
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF66BB6A),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? togglePasswordVisibility,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      cursorColor: const Color(0xFF2E7D32),
      style: GoogleFonts.poppins(color: const Color(0xFF2E7D32), fontSize: 16),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFE8F5E9),
        prefixIcon: Icon(prefixIcon, color: const Color(0xFF66BB6A)),
        hintText: hintText,
        hintStyle:
            GoogleFonts.poppins(color: Colors.green.shade700.withOpacity(0.7)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF66BB6A), width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.green.shade300, width: 1.3),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscureText ? Icons.visibility_off : Icons.visibility,
                  color: Colors.green.shade700,
                ),
                onPressed: togglePasswordVisibility,
              )
            : null,
      ),
    );
  }
}

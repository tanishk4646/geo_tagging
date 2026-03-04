
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:geo_tagging/core/services/auth_provider.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _oldPassCtl = TextEditingController();
  final _newPassCtl = TextEditingController();
  final _confirmPassCtl = TextEditingController();

  bool _updating = false;
  bool _showOld = false;
  bool _showNew = false;
  bool _showConfirm = false;

  String? _error;

  void _updatePassword() async {
    setState(() {
      _error = null;
    });

    if (_newPassCtl.text != _confirmPassCtl.text) {
      setState(() {
        _error = "New password and confirmation do not match.";
      });
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);

    setState(() {
      _updating = true;
    });

    final success = await auth.changePassword(
      currentPassword: _oldPassCtl.text,
      newPassword: _newPassCtl.text,
    );

    setState(() {
      _updating = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password updated successfully!"),
          backgroundColor: Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } else {
      setState(() {
        _error = auth.errorMessage ?? "Failed to update password.";
      });
    }
  }

  Widget _passwordField(
      TextEditingController ctl, String label, bool show, VoidCallback toggle) {
    return TextField(
      controller: ctl,
      obscureText: !show,
      style: GoogleFonts.poppins(
        color: const Color(0xFF2E7D32),
        fontWeight: FontWeight.w600,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(
          color: Colors.green[700],
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF66BB6A)),
        suffixIcon: IconButton(
          icon: Icon(
            show ? Icons.visibility : Icons.visibility_off,
            color: Colors.grey.shade700,
          ),
          onPressed: toggle,
        ),
        filled: true,
        fillColor: Colors.green[50]!.withOpacity(0.34),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.9),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.green.shade100, width: 1.2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
      ),
    );
  }

  @override
  void dispose() {
    _oldPassCtl.dispose();
    _newPassCtl.dispose();
    _confirmPassCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Change Password",
          style: GoogleFonts.poppins(
            color: const Color(0xFF2E7D32),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white.withOpacity(0.94),
        iconTheme: const IconThemeData(color: Color(0xFF2E7D32)),
        elevation: 2,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Card(
                  color: Colors.white.withOpacity(0.98),
                  elevation: 14,
                  shadowColor: const Color(0xFF2E7D32).withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 30, horizontal: 24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: Colors.green.shade100,
                          child: const Icon(
                            Icons.lock_reset,
                            size: 40,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Update Your Password",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: const Color(0xFF2E7D32),
                          ),
                        ),
                        const SizedBox(height: 28),
                        _passwordField(
                          _oldPassCtl,
                          "Current Password",
                          _showOld,
                          () => setState(() => _showOld = !_showOld),
                        ),
                        const SizedBox(height: 18),
                        _passwordField(
                          _newPassCtl,
                          "New Password",
                          _showNew,
                          () => setState(() => _showNew = !_showNew),
                        ),
                        const SizedBox(height: 18),
                        _passwordField(
                          _confirmPassCtl,
                          "Confirm Password",
                          _showConfirm,
                          () => setState(() => _showConfirm = !_showConfirm),
                        ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Text(
                              _error!,
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFD32F2F),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: _updating
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save, color: Colors.white),
                            label: Text(
                              _updating ? "Updating..." : "Update Password",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18)),
                              elevation: 8,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 20),
                            ),
                            onPressed: _updating ? null : _updatePassword,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


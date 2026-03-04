
import 'package:flutter/material.dart';
import 'package:geo_tagging/core/services/auth_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameCtl = TextEditingController();
  final _emailCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with current user data from AuthProvider
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    if (user != null) {
      _nameCtl.text = user.name ?? '';
      _emailCtl.text = user.email;
      _phoneCtl.text = user.phoneNumber ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Edit Profile",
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Icon(
                            Icons.account_circle,
                            color: Colors.green[300],
                            size: 54,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            "Update Details",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 21,
                              color: const Color(0xFF2E7D32),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildField(
                          controller: _nameCtl,
                          label: "Full Name",
                          icon: Icons.person,
                          keyboard: TextInputType.name,
                        ),
                        const SizedBox(height: 18),
                        _buildField(
                          controller: _emailCtl,
                          label: "Email",
                          icon: Icons.email,
                          keyboard: TextInputType.emailAddress,
                          // Email edit disabled (optional)
                          // enabled: false,
                        ),
                        const SizedBox(height: 18),
                        _buildField(
                          controller: _phoneCtl,
                          label: "Phone",
                          icon: Icons.phone,
                          keyboard: TextInputType.phone,
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: _saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.save, color: Colors.white),
                            label: Text(
                              _saving ? "Saving..." : "Save Changes",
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
                            onPressed: _saving
                                ? null
                                : () async {
                                    setState(() => _saving = true);

                                    // Call updateProfile() in AuthProvider
                                    final success =
                                        await authProvider.updateProfile(
                                      name: _nameCtl.text.trim(),
                                      phoneNumber: _phoneCtl.text.trim(),
                                      // Add bio, organization, location if needed here
                                    );

                                    if (success) {
                                      // Refresh user data from backend after update
                                      await authProvider.fetchCurrentProfile();

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content:
                                                  Text("Profile updated!")));
                                      Navigator.pop(context);
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(
                                              content: Text(authProvider
                                                      .errorMessage ??
                                                  "Failed to update profile")));
                                    }

                                    setState(() => _saving = false);
                                  },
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

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    bool enabled = true, // optional to disable fields
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      enabled: enabled, // can disable email editing if desired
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
        prefixIcon: Icon(icon, color: const Color(0xFF66BB6A)),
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
}

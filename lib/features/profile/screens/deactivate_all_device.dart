import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geo_tagging/core/theme/app_colors.dart';
import 'package:geo_tagging/core/theme/app_text_styles.dart';
import 'package:geo_tagging/core/theme/theme_extensions.dart';
import '../../../core/services/auth_provider.dart';

class DeactivateAccountScreen extends StatefulWidget {
  const DeactivateAccountScreen({super.key});

  @override
  State<DeactivateAccountScreen> createState() =>
      _DeactivateAccountScreenState();
}

class _DeactivateAccountScreenState extends State<DeactivateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  String? _selectedReason;

  final List<String> _deactivationReasons = [
    'Taking a break',
    'Privacy concerns',
    'Too many notifications',
    'Not useful anymore',
    'Found a better alternative',
    'Too much time consuming',
    'Other',
  ];

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleDeactivation() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a reason for deactivation'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    // Show final confirmation dialog
    final confirmed = await _showFinalConfirmationDialog();
    if (!confirmed) return;

    setState(() => _isLoading = true);

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final success = await auth.deactivateAccount(
        password: _passwordController.text,
      );

      setState(() => _isLoading = false);

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account deactivated successfully'),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
          // Navigate to login screen
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/login', (route) => false);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Failed to deactivate account. ${auth.errorMessage ?? "Please try again."}'),
              backgroundColor: AppColors.errorRed,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  Future<bool> _showFinalConfirmationDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppColors.errorRed, size: 28),
                const SizedBox(width: 12),
                Text('Final Confirmation', style: AppTextStyles.tileTitle),
              ],
            ),
            content: Text(
              'This action will deactivate your account. You can reactivate it by logging in again within 30 days. After 30 days, your account and data may be permanently deleted.\n\nAre you absolutely sure?',
              style: AppTextStyles.bodyText,
            ),
            actions: [
              TextButton(
                child: Text(
                  'Cancel',
                  style: AppTextStyles.buttonText
                      .copyWith(color: AppColors.primaryGreen),
                ),
                onPressed: () => Navigator.of(context).pop(false),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.errorRed,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Deactivate'),
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Deactivate Account", style: AppTextStyles.appBarTitle),
        elevation: 2,
        backgroundColor: AppColors.appBarBackground,
        iconTheme: const IconThemeData(color: AppColors.primaryGreen),
        centerTitle: true,
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
        decoration: context.backgroundGradient,
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.primaryGreen),
                    SizedBox(height: 16),
                    Text(
                      'Deactivating your account...',
                      style:
                          TextStyle(fontSize: 16, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: kToolbarHeight + 24,
                  left: 20,
                  right: 20,
                  bottom: 24,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Warning Card
                      _buildWarningCard(),
                      const SizedBox(height: 24),

                      // What Happens Section
                      _buildWhatHappensSection(),
                      const SizedBox(height: 24),

                      // Reason Selection
                      _buildReasonSection(),
                      const SizedBox(height: 24),

                      // Password Confirmation
                      _buildPasswordSection(),
                      const SizedBox(height: 32),

                      // Deactivate Button
                      _buildDeactivateButton(),
                      const SizedBox(height: 16),

                      // Cancel Button
                      _buildCancelButton(),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildWarningCard() {
    return Card(
      color: AppColors.errorRed.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.errorRed.withOpacity(0.3), width: 2),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.errorRed, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Account Deactivation',
                    style: AppTextStyles.tileTitle.copyWith(
                      color: AppColors.errorRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'This is a serious action. Please read carefully before proceeding.',
                    style: AppTextStyles.bodyText.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhatHappensSection() {
    return Card(
      color: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline,
                    color: AppColors.primaryGreen, size: 24),
                const SizedBox(width: 12),
                Text(
                  'What happens when you deactivate?',
                  style: AppTextStyles.tileTitle
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoItem(Icons.visibility_off,
                'Your profile will be hidden from other users'),
            const SizedBox(height: 12),
            _buildInfoItem(
                Icons.cancel, 'You will be logged out from all devices'),
            const SizedBox(height: 12),
            _buildInfoItem(Icons.pause_circle_outline,
                'Your data will be retained for 30 days'),
            const SizedBox(height: 12),
            _buildInfoItem(
                Icons.login, 'You can reactivate by logging in within 30 days'),
            const SizedBox(height: 12),
            _buildInfoItem(Icons.delete_forever,
                'After 30 days, your data may be permanently deleted'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.lightGreen, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyText.copyWith(fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildReasonSection() {
    return Card(
      color: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.feedback_outlined,
                    color: AppColors.warningYellow, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Why are you leaving?',
                  style: AppTextStyles.tileTitle
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Help us improve by sharing your reason',
              style: AppTextStyles.tileSubtitle.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 16),
            ..._deactivationReasons.map((reason) {
              return RadioListTile<String>(
                contentPadding: EdgeInsets.zero,
                title: Text(reason, style: AppTextStyles.bodyText),
                value: reason,
                groupValue: _selectedReason,
                activeColor: AppColors.primaryGreen,
                onChanged: (value) {
                  setState(() => _selectedReason = value);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordSection() {
    return Card(
      color: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lock_outline,
                    color: AppColors.errorRed, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Confirm your password',
                  style: AppTextStyles.tileTitle
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Enter your password to verify your identity',
              style: AppTextStyles.tileSubtitle.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: !_isPasswordVisible,
              style: AppTextStyles.bodyText,
              decoration: InputDecoration(
                hintText: 'Enter your password',
                hintStyle: AppTextStyles.tileSubtitle,
                prefixIcon:
                    const Icon(Icons.lock, color: AppColors.primaryGreen),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: AppColors.lightGreen,
                  ),
                  onPressed: () {
                    setState(() => _isPasswordVisible = !_isPasswordVisible);
                  },
                ),
                filled: true,
                fillColor: Colors.white.withOpacity(0.8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.primaryGreen, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.errorRed, width: 2),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeactivateButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _handleDeactivation,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.errorRed,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_off, size: 22),
            const SizedBox(width: 10),
            Text(
              'Deactivate Account',
              style: AppTextStyles.buttonText.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryGreen,
          side: const BorderSide(color: AppColors.primaryGreen, width: 2),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          'Cancel',
          style: AppTextStyles.buttonText.copyWith(
            color: AppColors.primaryGreen,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

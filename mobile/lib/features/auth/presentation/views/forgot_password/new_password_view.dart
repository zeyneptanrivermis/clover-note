import 'package:flutter/material.dart';
import '../../../../../shared/ui/components/app_text_field.dart';
import '../../../../../shared/ui/components/app_button.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../widgets/password_strength_meter.dart';

class NewPasswordView extends StatefulWidget {
  const NewPasswordView({super.key});

  @override
  State<NewPasswordView> createState() => _NewPasswordViewState();
}

class _NewPasswordViewState extends State<NewPasswordView> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleUpdatePassword() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network request
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      
      // Navigate back to Login (Dismiss all recovery screens)
      Navigator.of(context).popUntil((route) => route.isFirst);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password Updated Successfully! Please login.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDarkPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Security',
          style: TextStyle(
            color: Colors.white, // Changed from design's secondary color to white for better visibility or per preference
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text(
              'New Password',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Set a strong password to keep your university study notes secure.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            
            AppTextField(
              label: 'NEW PASSWORD',
              hintText: 'Enter new password',
              controller: _passwordController,
              isPassword: true,
              onChanged: (value) => setState(() {}),
            ),
            
            PasswordStrengthMeter(password: _passwordController.text),
            
            const SizedBox(height: 16),
            
            AppTextField(
              label: 'CONFIRM NEW PASSWORD',
              hintText: 'Re-type new password',
              controller: _confirmPasswordController,
              isPassword: true,
            ),
            
            const SizedBox(height: 32),
            
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bgDarkSecondary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SECURITY REQUIREMENTS',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  SizedBox(height: 16),
                  _RequirementItem(label: 'At least 8 characters', isValid: true), // Static checklist for now or implement logic
                  SizedBox(height: 12),
                  _RequirementItem(label: 'Include a symbol (@, #, \$)', isValid: true),
                  SizedBox(height: 12),
                  _RequirementItem(label: 'One uppercase letter', isValid: false),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            AppButton(
              text: 'Update Password',
              icon: Icons.refresh_rounded,
              onPressed: _handleUpdatePassword,
              isLoading: _isLoading,
            ),
            
            const SizedBox(height: 16),
            const Text(
              'By updating your password, you will be logged out of all other active sessions for security.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequirementItem extends StatelessWidget {
  final String label;
  final bool isValid;

  const _RequirementItem({required this.label, required this.isValid});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          isValid ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          color: isValid ? AppColors.statusSuccess : AppColors.textSecondary,
          size: 16,
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            color: isValid ? Colors.white : AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

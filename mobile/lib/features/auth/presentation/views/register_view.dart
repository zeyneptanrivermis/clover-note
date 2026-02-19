import 'package:flutter/material.dart';
import '../../../../shared/ui/components/app_text_field.dart';
import '../../../../shared/ui/components/app_button.dart';
import '../widgets/password_strength_meter.dart';
import '../../../../core/theme/app_colors.dart';

import '../pages/complete_profile_page.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    setState(() {
      _isLoading = true;
      _confirmPasswordError = null;
    });

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
         _confirmPasswordError = 'Passwords do not match';
         _isLoading = false;
      });
      return;
    }

    // Simulate network request
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      // TODO: Implement actual register logic
      print('Register with: ${_emailController.text}, ${_passwordController.text}');
      
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CompleteProfilePage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),

        // Removed University Selection as per request
        // Removed "Join 50,000+ Students" banner as per request
        
        // Email Field (labeled 'University Email' in design, keeping generic 'Email' or 'University Email'?)
        // Design says "University Email". I will stick to "University Email" for the label to match design,
        // even though university selection is removed, it might still be a student app.
        AppTextField(
          label: 'University Email', 
          hintText: 'name@university.edu',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        
        const SizedBox(height: 16),
        
        // Password Field
        AppTextField(
          label: 'Create Password',
          hintText: 'Min. 8 characters',
          controller: _passwordController,
          isPassword: true,
          prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
          onChanged: (value) => setState(() {}), // Trigger rebuild for strength meter
        ),
        
        // Password Strength Meter
        PasswordStrengthMeter(password: _passwordController.text),
        
        const SizedBox(height: 16),

        // Confirm Password Field
        AppTextField(
          label: 'Confirm Password',
          hintText: 'Re-enter your password',
          controller: _confirmPasswordController,
          isPassword: true,
          errorText: _confirmPasswordError,
          prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
        ),
        
        const SizedBox(height: 24),
        
        // Register Button
        AppButton(
          text: 'Join NoteShare',
          icon: Icons.arrow_forward,
          onPressed: _handleRegister,
          isLoading: _isLoading,
        ),
      ],
    );
  }
}

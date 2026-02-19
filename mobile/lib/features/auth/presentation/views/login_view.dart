import 'package:flutter/material.dart';
import '../../../../shared/ui/components/app_text_field.dart';
import '../../../../shared/ui/components/app_button.dart';
import '../../../../core/theme/app_colors.dart';

import 'forgot_password/forgot_password_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network request
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      // TODO: Implement actual login logic
      print('Login with: ${_emailController.text}, ${_passwordController.text}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        
        // Email Field
        AppTextField(
          label: 'Email',
          hintText: 'name@example.com',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        
        const SizedBox(height: 16),
        
        // Password Field
        AppTextField(
          label: 'Password',
          hintText: 'Enter your password',
          controller: _passwordController,
          isPassword: true,
        ),
        
        const SizedBox(height: 12),
        
        // Forgot Password
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              // TODO: Handle forgot password
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ForgotPasswordView()),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Forgot Password?'),
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Login Button
        AppButton(
          text: 'Login',
          onPressed: _handleLogin,
          isLoading: _isLoading,
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../../shared/ui/components/app_text_field.dart';
import '../../../../../shared/ui/components/app_button.dart';
import '../../../../../core/theme/app_colors.dart';
import 'otp_verification_view.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleSendResetLink() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network request
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      
      // Navigate to OTP Verification
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OtpVerificationView(email: _emailController.text),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? Colors.white : AppColors.lightHeading,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'RECOVERY',
          style: TextStyle(
            color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lock_reset_rounded,
                size: 48,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Forgot Password?',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'No worries! Enter your university email and we\'ll send you recovery instructions.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),
            
            AppTextField(
              label: 'UNIVERSITY EMAIL',
              hintText: 'e.g., student@university.edu',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icon(
                Icons.alternate_email_rounded,
                color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                size: 20,
              ),
            ),
            
            const SizedBox(height: 32),
            
            AppButton(
              text: 'Send Reset Link',
              icon: Icons.arrow_forward,
              onPressed: _handleSendResetLink,
              isLoading: _isLoading,
            ),
            
            const Spacer(),
            
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back, size: 16, color: primaryColor),
              label: Text(
                'Back to Login',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Need more help? ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                    fontSize: 12,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    // TODO: Implement contact support
                  },
                  child: Text(
                    'Contact Registrar',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

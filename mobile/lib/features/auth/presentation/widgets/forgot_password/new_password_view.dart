import 'package:flutter/material.dart';
import 'package:mobile/shared/ui/components/app_text_field.dart';
import 'package:mobile/shared/ui/components/app_button.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../widgets/password_strength_meter.dart';

class NewPasswordView extends StatefulWidget {
  const NewPasswordView({super.key});

  @override
  State<NewPasswordView> createState() => _NewPasswordViewState();
}

class _NewPasswordViewState extends State<NewPasswordView> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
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
        const SnackBar(
          content: Text('Password Updated Successfully! Please login.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.secondary;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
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
          'Security',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: isDark ? Colors.white : AppColors.lightHeading,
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
            Text(
              'New Password',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: 24,
                color: isDark ? Colors.white : AppColors.lightHeading,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Set a strong password to keep your university study notes secure.',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 14,
                color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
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
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                border: theme.cardTheme.shape is RoundedRectangleBorder
                    ? Border.fromBorderSide(
                        (theme.cardTheme.shape as RoundedRectangleBorder).side,
                      )
                    : Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : AppColors.lightSurface,
                      ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SECURITY REQUIREMENTS',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.darkSubtle
                          : AppColors.lightSubtle,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _RequirementItem(
                    label: 'At least 8 characters',
                    isValid: true,
                    theme: theme,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),
                  _RequirementItem(
                    label: 'Include a symbol (@, #, \$)',
                    isValid: true,
                    theme: theme,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),
                  _RequirementItem(
                    label: 'One uppercase letter',
                    isValid: false,
                    theme: theme,
                    isDark: isDark,
                  ),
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
            Text(
              'By updating your password, you will be logged out of all other active sessions for security.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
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
  final ThemeData theme;
  final bool isDark;

  const _RequirementItem({
    required this.label,
    required this.isValid,
    required this.theme,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final emerald = theme.colorScheme.tertiary;
    return Row(
      children: [
        Icon(
          isValid ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          color: isValid ? emerald : AppColors.lightSubtle,
          size: 16,
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isValid
                ? (isDark ? Colors.white : AppColors.lightHeading)
                : AppColors.lightSubtle,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

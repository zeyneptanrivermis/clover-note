import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';

class NewPasswordView extends ConsumerStatefulWidget {
  final String email;
  final String token;

  const NewPasswordView({
    super.key,
    required this.email,
    required this.token,
  });

  @override
  ConsumerState<NewPasswordView> createState() => _NewPasswordViewState();
}

class _NewPasswordViewState extends ConsumerState<NewPasswordView> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdatePassword() async {
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password.isEmpty || confirmPassword.isEmpty) {
      _showSnackBar('LÃ¼tfen tÃ¼m alanlarÄ± doldurun.', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar('Åifreler eÅŸleÅŸmiyor.', isError: true);
      return;
    }

    ref.read(authProvider.notifier).clearError();

    final success = await ref.read(authProvider.notifier).resetPassword(
      widget.email,
      password,
      widget.token,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Åifreniz baÅŸarÄ±yla gÃ¼ncellendi. GiriÅŸ yapabilirsiniz.'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      final error = ref.read(authProvider).errorMessage;
      if (error != null) {
        _showSnackBar(error, isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? AppColors.white : AppColors.lightHeading,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Åifre GÃ¼ncelle',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: isDark ? AppColors.white : AppColors.lightHeading,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(
              'Yeni Åifre',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: 24,
                color: isDark ? AppColors.white : AppColors.brandHeading,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'GÃ¼venli bir ÅŸifre belirleyin.',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 14,
                color: isDark ? AppColors.brandSubtle : AppColors.brandSubtle,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            _buildLabel('Yeni Åifre', theme, isDark),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Yeni Åifre',
              controller: _passwordController,
              hintText: 'Yeni ÅŸifrenizi girin',
              obscureText: !_isPasswordVisible,
              onChanged: (_) => setState(() {}),
              enabled: !isLoading,
              suffixIcon: IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.brandSubtle,
                  size: 20,
                ),
                onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
              ),
            ),
            const SizedBox(height: 16),

            _buildLabel('Åifre Tekrar', theme, isDark),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Åifre Tekrar',
              controller: _confirmPasswordController,
              hintText: 'Åifrenizi tekrar girin',
              obscureText: !_isConfirmPasswordVisible,
              enabled: !isLoading,
              suffixIcon: IconButton(
                icon: Icon(
                  _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.brandSubtle,
                  size: 20,
                ),
                onPressed: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
              ),
            ),
            const SizedBox(height: 40),

            Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  if (!isLoading)
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                ],
              ),
              child: ElevatedButton(
                onPressed: isLoading ? null : _handleUpdatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor: primaryColor.withOpacity(0.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'Åifremi GÃ¼ncelle',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, ThemeData theme, bool isDark) {
    return Text(
      text,
      style: theme.textTheme.bodyLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.darkBody : AppColors.lightBody,
      ),
    );
  }
}


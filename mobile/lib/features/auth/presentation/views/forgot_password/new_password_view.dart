import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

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
      CloverAlert.show(
        context,
        title: 'Uyarı',
        message: 'Lütfen tüm alanları doldurun.',
        type: CloverAlertType.warning,
      );
      return;
    }

    if (password != confirmPassword) {
      CloverAlert.show(
        context,
        title: 'Uyarı',
        message: 'Şifreler eşleşmiyor.',
        type: CloverAlertType.warning,
      );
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
      CloverAlert.show(
        context,
        title: 'Başarılı',
        message: 'Şifreniz başarıyla güncellendi. Giriş yapabilirsiniz.',
        type: CloverAlertType.success,
      );
    } else {
      final error = ref.read(authProvider).errorMessage;
      if (error != null) {
        CloverAlert.show(
          context,
          title: 'Hata',
          message: error,
          type: CloverAlertType.error,
        );
      }
    }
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
          'Şifre Güncelle',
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
              'Yeni Şifre',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: 24,
                color: isDark ? AppColors.white : AppColors.brandHeading,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Güvenli bir şifre belirleyin.',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 14,
                color: isDark ? AppColors.brandSubtle : AppColors.brandSubtle,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            _buildLabel('Yeni Şifre', theme, isDark),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Yeni Şifre',
              controller: _passwordController,
              hintText: 'Yeni şifrenizi girin',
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

            _buildLabel('Şifre Tekrar', theme, isDark),
            const SizedBox(height: 8),
            AppTextField(
              label: 'Şifre Tekrar',
              controller: _confirmPasswordController,
              hintText: 'Şifrenizi tekrar girin',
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
                        'Şifremi Güncelle',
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

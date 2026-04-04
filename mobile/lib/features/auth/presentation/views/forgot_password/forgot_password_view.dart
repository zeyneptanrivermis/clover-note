import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/shared/ui/base/app_text_field.dart';
import 'package:mobile/shared/ui/base/app_button.dart';
import 'new_password_view.dart';

class ForgotPasswordView extends ConsumerStatefulWidget {
  final TextEditingController? controller;

  const ForgotPasswordView({super.key, this.controller});

  @override
  ConsumerState<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends ConsumerState<ForgotPasswordView> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendResetLink() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showSnackBar('LÃ¼tfen e-posta adresinizi girin.', isError: true);
      return;
    }

    ref.read(authProvider.notifier).clearError();

    final token = await ref.read(authProvider.notifier).forgotPassword(email);

    if (!mounted) return;

    if (token != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NewPasswordView(email: email, token: token),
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

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? AppColors.white : AppColors.lightHeading,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.school, color: AppColors.white, size: 18),
            ),
            const SizedBox(width: 8),
            Text(
              'CloverNote',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: isDark ? AppColors.white : AppColors.lightHeading,
                fontSize: 18,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.lock_reset, size: 48, color: primaryColor),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Åifre SÄ±fÄ±rlama',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontSize: 28,
                        color: isDark ? AppColors.white : AppColors.lightHeading,
                        letterSpacing: -1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'E-posta adresinizi girin, size ÅŸifre sÄ±fÄ±rlama baÄŸlantÄ±sÄ± gÃ¶nderelim.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 16,
                        color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              AppTextField(
                label: 'E-posta',
                controller: _emailController,
                hintText: 'isim@email.com',
                prefixIcon: const Icon(Icons.email_outlined, size: 20),
                keyboardType: TextInputType.emailAddress,
                enabled: !authState.isLoading,
              ),
              const SizedBox(height: 32),
              AppButton(
                text: 'SÄ±fÄ±rlama BaÄŸlantÄ±sÄ± GÃ¶nder',
                onPressed: _handleSendResetLink,
                isLoading: authState.isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


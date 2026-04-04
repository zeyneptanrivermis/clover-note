import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/auth/presentation/widgets/password_strength_meter.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/features/auth/presentation/pages/complete_profile_page.dart';

class RegisterView extends ConsumerStatefulWidget {
  final VoidCallback onLogin;

  const RegisterView({
    super.key,
    required this.onLogin,
  });

  @override
  ConsumerState<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends ConsumerState<RegisterView> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (firstName.isEmpty || lastName.isEmpty || username.isEmpty ||
        email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showSnackBar('LÃ¼tfen tÃ¼m alanlarÄ± doldurun.', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar('Åifreler eÅŸleÅŸmiyor.', isError: true);
      return;
    }

    ref.read(authProvider.notifier).clearError();

    final success = await ref.read(authProvider.notifier).register(
      email,
      password,
      firstName,
      lastName,
      username,
    );

    if (!mounted) return;

    if (success) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CompleteProfilePage()),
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
    final authState = ref.watch(authProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hesap OluÅŸtur',
          style: GoogleFonts.outfit(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.white : AppColors.brandPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Akademik aÄŸÄ±nÄ±za katÄ±lmak iÃ§in kayÄ±t olun.',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 16,
            color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
          ),
        ),
        const SizedBox(height: 28),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Ad', theme, isDark),
                  const SizedBox(height: 8),
                  AppTextField(
                    label: 'Ad',
                    controller: _firstNameController,
                    hintText: 'AdÄ±nÄ±z',
                    enabled: !authState.isLoading,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Soyad', theme, isDark),
                  const SizedBox(height: 8),
                  AppTextField(
                    label: 'Soyad',
                    controller: _lastNameController,
                    hintText: 'SoyadÄ±nÄ±z',
                    enabled: !authState.isLoading,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        _buildLabel('KullanÄ±cÄ± AdÄ±', theme, isDark),
        const SizedBox(height: 8),
        AppTextField(
          label: 'KullanÄ±cÄ± AdÄ±',
          controller: _usernameController,
          hintText: '@kullanici',
          prefixIcon: const Icon(Icons.alternate_email, size: 20),
          enabled: !authState.isLoading,
        ),
        const SizedBox(height: 16),

        _buildLabel('E-posta', theme, isDark),
        const SizedBox(height: 8),
        AppTextField(
          label: 'E-posta',
          controller: _emailController,
          hintText: 'isim@email.com',
          prefixIcon: const Icon(Icons.email_outlined, size: 20),
          keyboardType: TextInputType.emailAddress,
          enabled: !authState.isLoading,
        ),
        const SizedBox(height: 16),

        _buildLabel('Åifre', theme, isDark),
        const SizedBox(height: 8),
        AppTextField(
          label: 'Åifre',
          controller: _passwordController,
          hintText: 'Min. 6 karakter',
          prefixIcon: const Icon(Icons.lock_outline, size: 20),
          obscureText: !_isPasswordVisible,
          enabled: !authState.isLoading,
          onChanged: (_) => setState(() {}),
          suffixIcon: IconButton(
            icon: Icon(
              _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
              color: AppColors.lightSubtle,
              size: 20,
            ),
            onPressed: () =>
                setState(() => _isPasswordVisible = !_isPasswordVisible),
          ),
        ),
        PasswordStrengthMeter(password: _passwordController.text),
        const SizedBox(height: 16),

        _buildLabel('Åifre Tekrar', theme, isDark),
        const SizedBox(height: 8),
        AppTextField(
          label: 'Åifre Tekrar',
          controller: _confirmPasswordController,
          hintText: 'Åifrenizi tekrar girin',
          prefixIcon: const Icon(Icons.security_outlined, size: 20),
          obscureText: !_isConfirmPasswordVisible,
          enabled: !authState.isLoading,
          suffixIcon: IconButton(
            icon: Icon(
              _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
              color: AppColors.lightSubtle,
              size: 20,
            ),
            onPressed: () => setState(
                () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
          ),
        ),
        const SizedBox(height: 32),

        AppButton(
          text: 'KayÄ±t Ol',
          onPressed: _handleRegister,
          isLoading: authState.isLoading,
        ),
      ],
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


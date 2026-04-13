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
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _acceptTerms = false;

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
    if (!_acceptTerms) {
      _showSnackBar('Kullanım koşullarını kabul etmelisiniz.', isError: true);
      return;
    }

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        username.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showSnackBar('Lütfen tüm alanları doldurun.', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar('Şifreler eşleşmiyor.', isError: true);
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
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final authState = ref.watch(authProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hesap Oluştur',
          style: GoogleFonts.outfit(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.white : AppColors.n900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Akademik ağınıza katılmak için kayıt olun.',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
          ),
        ),
        const SizedBox(height: 22),

        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: 'Ad',
                controller: _firstNameController,
                hintText: 'Adınız',
                enabled: !authState.isLoading,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                label: 'Soyad',
                controller: _lastNameController,
                hintText: 'Soyadınız',
                enabled: !authState.isLoading,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        AppTextField(
          label: 'Kullanıcı Adı',
          controller: _usernameController,
          hintText: '@kullanici',
          prefixIcon: Icon(
            Icons.alternate_email,
            size: 20,
            color: isDark ? AppColors.n500 : AppColors.n400,
          ),
          enabled: !authState.isLoading,
        ),
        const SizedBox(height: 14),

        AppTextField(
          label: 'E-posta',
          controller: _emailController,
          hintText: 'isim@email.com',
          prefixIcon: Icon(
            Icons.email_outlined,
            size: 20,
            color: isDark ? AppColors.n500 : AppColors.n400,
          ),
          keyboardType: TextInputType.emailAddress,
          enabled: !authState.isLoading,
        ),
        const SizedBox(height: 14),

        AppTextField(
          label: 'Şifre',
          controller: _passwordController,
          hintText: 'Min. 6 karakter',
          prefixIcon: Icon(
            Icons.lock_outline,
            size: 20,
            color: isDark ? AppColors.n500 : AppColors.n400,
          ),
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
        const SizedBox(height: 14),

        AppTextField(
          label: 'Şifre Tekrar',
          controller: _confirmPasswordController,
          hintText: 'Şifrenizi tekrar girin',
          prefixIcon: Icon(
            Icons.security_outlined,
            size: 20,
            color: isDark ? AppColors.n500 : AppColors.n400,
          ),
          obscureText: !_isConfirmPasswordVisible,
          enabled: !authState.isLoading,
          suffixIcon: IconButton(
            icon: Icon(
              _isConfirmPasswordVisible
                  ? Icons.visibility
                  : Icons.visibility_off,
              color: AppColors.lightSubtle,
              size: 20,
            ),
            onPressed: () => setState(
                () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
          ),
        ),
        const SizedBox(height: 18),

        GestureDetector(
          onTap: () => setState(() => _acceptTerms = !_acceptTerms),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: Checkbox(
                  value: _acceptTerms,
                  onChanged: (v) =>
                      setState(() => _acceptTerms = v ?? false),
                  activeColor: primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                  side: BorderSide(
                      color: isDark ? AppColors.n600 : AppColors.n300,
                      width: 1.5),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color:
                          isDark ? AppColors.darkBody : AppColors.lightBody,
                    ),
                    children: [
                      const TextSpan(text: 'Kullanım '),
                      TextSpan(
                        text: 'Koşullarını',
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: ' ve '),
                      TextSpan(
                        text: 'Gizlilik Politikasını',
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: ' kabul ediyorum.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        AppButton(
          text: 'Kayıt Ol',
          onPressed: _handleRegister,
          isLoading: authState.isLoading,
        ),
      ],
    );
  }
}

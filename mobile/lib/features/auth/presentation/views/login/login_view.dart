import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/auth/presentation/views/forgot_password/forgot_password_view.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/core/services/signalr_service.dart';

class LoginView extends ConsumerStatefulWidget {
  final VoidCallback onSignUp;

  const LoginView({
    super.key,
    required this.onSignUp,
  });

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('Lütfen e-posta ve şifrenizi girin.', isError: true);
      return;
    }

    ref.read(authProvider.notifier).clearError();

    final success = await ref.read(authProvider.notifier).login(email, password);

    if (!mounted) return;

    if (success) {
      await SignalRService.instance.connect();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => MainWrapper()),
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
        backgroundColor:
            isError ? AppColors.errorPrimary : AppColors.successPrimary,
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
          'Hoş Geldiniz',
          style: GoogleFonts.outfit(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.white : AppColors.n900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Akademik notlarınıza erişmek için giriş yapın.',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
          ),
        ),
        const SizedBox(height: 24),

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
          hintText: 'Şifrenizi girin',
          prefixIcon: Icon(
            Icons.lock_outline,
            size: 20,
            color: isDark ? AppColors.n500 : AppColors.n400,
          ),
          obscureText: !_isPasswordVisible,
          enabled: !authState.isLoading,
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
        const SizedBox(height: 14),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => setState(() => _rememberMe = !_rememberMe),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _rememberMe,
                      onChanged: (v) =>
                          setState(() => _rememberMe = v ?? false),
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
                  const SizedBox(width: 8),
                  Text(
                    'Beni hatırla',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: isDark ? AppColors.darkBody : AppColors.lightBody,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ForgotPasswordView(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Şifremi unuttum',
                style: GoogleFonts.inter(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),
        AppButton(
          text: 'Giriş Yap',
          onPressed: _handleSignIn,
          isLoading: authState.isLoading,
        ),
      ],
    );
  }
}

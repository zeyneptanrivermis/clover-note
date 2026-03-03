import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../navigation/presentation/pages/main_wrapper.dart';
import 'forgot_password/forgot_password_view.dart';

class LoginView extends StatefulWidget {
  final VoidCallback onSignUp;
  const LoginView({super.key, required this.onSignUp});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignIn() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainWrapper()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Welcome Header
        Text(
          'Tekrar Hoş Geldiniz',
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: 30,
            color: isDark ? Colors.white : AppColors.lightHeading,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Akademik ağınıza erişmek için giriş yapın.',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 16,
            color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
          ),
        ),
        const SizedBox(height: 32),

        // Email Field
        _buildLabel('Üniversite E-postası', theme, isDark),
        const SizedBox(height: 8),
        _buildTextField(
          controller: _emailController,
          hint: 'isim@universite.edu',
          theme: theme,
          isDark: isDark,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),

        // Password Field
        _buildLabel('Şifre', theme, isDark),
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.centerRight,
          children: [
            _buildTextField(
              controller: _passwordController,
              hint: 'Şifrenizi girin',
              theme: theme,
              isDark: isDark,
              isPassword: true,
              obscureText: !_isPasswordVisible,
            ),
            Positioned(
              right: 8,
              child: IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.lightSubtle,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _isPasswordVisible = !_isPasswordVisible),
              ),
            ),
          ],
        ),

        // Forgot Password
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ForgotPasswordView(),
                  ),
                );
              },
              child: Text(
                'Şifrenizi mi unuttunuz?',
                style: GoogleFonts.inter(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),

        // Sign In Button
        const SizedBox(height: 32),
        Container(
          width: double.infinity,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _handleSignIn,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'Giriş Yap',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        // Signup Link
        const SizedBox(height: 32),
        Center(
          child: GestureDetector(
            onTap: widget.onSignUp,
            child: RichText(
              text: TextSpan(
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                  fontSize: 15,
                ),
                children: [
                  TextSpan(text: "Hesabınız yok mu? "),
                  TextSpan(
                    text: 'Kayıt Ol',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required ThemeData theme,
    required bool isDark,
    bool isPassword = false,
    bool obscureText = false,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: isDark ? Colors.white : Colors.black,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: AppColors.lightSubtle,
        ),
        filled: true,
        fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: theme.inputDecorationTheme.border,
        enabledBorder: theme.inputDecorationTheme.enabledBorder,
        focusedBorder: theme.inputDecorationTheme.focusedBorder?.copyWith(
          borderSide: BorderSide(color: theme.colorScheme.primary),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}

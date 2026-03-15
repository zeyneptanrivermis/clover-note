import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/auth/presentation/widgets/password_strength_meter.dart';
import '../../controllers/auth_controller.dart';
import '../../pages/complete_profile_page.dart';

class RegisterView extends StatefulWidget {
  final VoidCallback onLogin;
  final AuthController controller;

  const RegisterView({
    super.key,
    required this.onLogin,
    required this.controller,
  });

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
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
      _showSnackBar('Lütfen tüm alanları doldurun.', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar('Şifreler eşleşmiyor.', isError: true);
      return;
    }

    widget.controller.clearError();

    final success = await widget.controller.register(
      firstName: firstName,
      lastName: lastName,
      username: username,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );

    if (!mounted) return;

    if (success) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CompleteProfilePage()),
      );
    } else if (widget.controller.state.errorMessage != null) {
      _showSnackBar(widget.controller.state.errorMessage!, isError: true);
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

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isLoading = widget.controller.state.isLoading;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hesap Oluştur',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: 30,
                color: isDark ? Colors.white : AppColors.lightHeading,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Akademik ağınıza katılmak için kayıt olun.',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 16,
                color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
              ),
            ),
            const SizedBox(height: 28),

            // Ad & Soyad yan yana
            Row(
              children: [
                Expanded(
                  child: _buildField(
                    label: 'Ad',
                    hint: 'Adınız',
                    controller: _firstNameController,
                    theme: theme,
                    isDark: isDark,
                    enabled: !isLoading,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildField(
                    label: 'Soyad',
                    hint: 'Soyadınız',
                    controller: _lastNameController,
                    theme: theme,
                    isDark: isDark,
                    enabled: !isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildField(
              label: 'Kullanıcı Adı',
              hint: '@kullanici',
              controller: _usernameController,
              theme: theme,
              isDark: isDark,
              enabled: !isLoading,
            ),
            const SizedBox(height: 16),

            _buildField(
              label: 'E-posta',
              hint: 'isim@email.com',
              controller: _emailController,
              theme: theme,
              isDark: isDark,
              keyboardType: TextInputType.emailAddress,
              enabled: !isLoading,
            ),
            const SizedBox(height: 16),

            _buildField(
              label: 'Şifre',
              hint: 'Min. 8 karakter',
              controller: _passwordController,
              theme: theme,
              isDark: isDark,
              isPassword: true,
              isVisible: _isPasswordVisible,
              onToggleVisibility: () =>
                  setState(() => _isPasswordVisible = !_isPasswordVisible),
              onChanged: (_) => setState(() {}),
              enabled: !isLoading,
            ),
            PasswordStrengthMeter(password: _passwordController.text),
            const SizedBox(height: 16),

            _buildField(
              label: 'Şifre Tekrar',
              hint: 'Şifrenizi tekrar girin',
              controller: _confirmPasswordController,
              theme: theme,
              isDark: isDark,
              isPassword: true,
              isVisible: _isConfirmPasswordVisible,
              onToggleVisibility: () => setState(
                  () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
              enabled: !isLoading,
            ),
            const SizedBox(height: 32),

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
                onPressed: isLoading ? null : _handleRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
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
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        'Kayıt Ol',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required ThemeData theme,
    required bool isDark,
    bool isPassword = false,
    bool isVisible = false,
    bool enabled = true,
    TextInputType? keyboardType,
    VoidCallback? onToggleVisibility,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkBody : AppColors.lightBody,
          ),
        ),
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.centerRight,
          children: [
            TextField(
              controller: controller,
              obscureText: isPassword && !isVisible,
              keyboardType: keyboardType,
              enabled: enabled,
              onChanged: onChanged,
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
            ),
            if (isPassword && onToggleVisibility != null)
              Positioned(
                right: 8,
                child: IconButton(
                  icon: Icon(
                    isVisible ? Icons.visibility : Icons.visibility_off,
                    color: AppColors.lightSubtle,
                    size: 20,
                  ),
                  onPressed: onToggleVisibility,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
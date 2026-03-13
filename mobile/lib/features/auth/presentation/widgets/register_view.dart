import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../pages/complete_profile_page.dart';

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
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isPasswordVisible = false;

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

  Future<void> _handleSignUp() async {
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
        password.isEmpty) {
      _showSnackBar('Lütfen tüm alanları doldurun.', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar('Şifreler eşleşmiyor.', isError: true);
      return;
    }

    if (password.length < 6) {
      _showSnackBar('Şifre en az 6 karakter olmalıdır.', isError: true);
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
      _showSnackBar(
        widget.controller.state.successMessage ??
            'Kayıt başarılı! Lütfen e-postanızı doğrulayın.',
      );
      // Kayıt başarılı → Profil Tamamlama sayfasına yönlendir
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CompleteProfilePage()),
          );
        }
      });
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
        duration: Duration(seconds: isError ? 3 : 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor =
        theme.colorScheme.secondary; // Blue Branding for Register

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isLoading = widget.controller.state.isLoading;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Hesap Oluştur',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: 32,
                color: isDark ? Colors.white : AppColors.lightHeading,
                letterSpacing: -1.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Hesabınızı oluşturun ve akademik çalışmalara başlayın.',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 16,
                color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
              ),
            ),
            const SizedBox(height: 32),

            // First Name & Last Name
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Ad', theme, isDark),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _firstNameController,
                        hint: 'Adınız',
                        theme: theme,
                        isDark: isDark,
                        enabled: !isLoading,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Soyad', theme, isDark),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _lastNameController,
                        hint: 'Soyadınız',
                        theme: theme,
                        isDark: isDark,
                        enabled: !isLoading,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Username
            _buildLabel('Kullanıcı Adı', theme, isDark),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _usernameController,
              hint: 'kullanici_adiniz',
              theme: theme,
              isDark: isDark,
              enabled: !isLoading,
            ),
            const SizedBox(height: 20),

            // Email
            _buildLabel('E-posta', theme, isDark),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _emailController,
              hint: 'isminiz@email.com',
              theme: theme,
              isDark: isDark,
              keyboardType: TextInputType.emailAddress,
              enabled: !isLoading,
            ),
            const SizedBox(height: 20),

            // Password
            _buildLabel('Şifre', theme, isDark),
            const SizedBox(height: 8),
            Stack(
              alignment: Alignment.centerRight,
              children: [
                _buildTextField(
                  controller: _passwordController,
                  hint: 'Güçlü bir şifre oluşturun',
                  theme: theme,
                  isDark: isDark,
                  isPassword: true,
                  obscureText: !_isPasswordVisible,
                  onChanged: (v) => setState(() {}),
                  enabled: !isLoading,
                ),
                Positioned(
                  right: 8,
                  child: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: AppColors.lightSubtle,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _isPasswordVisible = !_isPasswordVisible),
                  ),
                ),
              ],
            ),

            // Password Strength Indicator
            if (_passwordController.text.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildEmeraldStrengthIndicator(theme),
              const SizedBox(height: 16),
              _buildEmeraldChecklist(theme),
            ],

            const SizedBox(height: 24),

            // Confirm Password
            _buildLabel('Şifreyi Onayla', theme, isDark),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _confirmPasswordController,
              hint: 'Şifrenizi onaylayın',
              theme: theme,
              isDark: isDark,
              isPassword: true,
              obscureText: true,
              enabled: !isLoading,
            ),

            const SizedBox(height: 32),

            // Create Account Button
            const SizedBox(height: 32),
            Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  if (!isLoading)
                    BoxShadow(
                      color: primaryColor.withOpacity(0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                ],
              ),
              child: ElevatedButton(
                onPressed: isLoading ? null : _handleSignUp,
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
                        'Hesap Oluştur',
                        style: GoogleFonts.lexend(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 24),

            // Terms
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.lexend(
                      fontSize: 10,
                      color: AppColors.lightSubtle,
                      height: 1.5,
                    ),
                    children: [
                      TextSpan(
                          text: 'Kayıt olarak şunları kabul etmiş olursunuz: '),
                      TextSpan(
                        text: 'Hizmet Şartları',
                        style: GoogleFonts.lexend(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const TextSpan(text: ' ve '),
                      TextSpan(
                        text: 'Gizlilik Politikası',
                        style: GoogleFonts.lexend(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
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
    bool enabled = true,
    Function(String)? onChanged,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      onChanged: onChanged,
      keyboardType: keyboardType,
      enabled: enabled,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: isDark ? Colors.white : Colors.black,
      ),
      decoration: InputDecoration(
        hintText: null,
        filled: true,
        fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: theme.inputDecorationTheme.border,
        enabledBorder: theme.inputDecorationTheme.enabledBorder,
        focusedBorder: theme.inputDecorationTheme.focusedBorder?.copyWith(
          borderSide: BorderSide(color: theme.colorScheme.secondary),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  Widget _buildEmeraldStrengthIndicator(ThemeData theme) {
    final password = _passwordController.text;
    final strength = _calculateStrength(password);
    final emerald = theme.colorScheme.tertiary;
    final weakColor = Colors.red.shade400;
    final mediumColor = Colors.orange.shade400;

    final Color barColor;
    final String label;

    if (strength <= 1) {
      barColor = weakColor;
      label = 'Zayıf';
    } else if (strength <= 2) {
      barColor = mediumColor;
      label = 'Orta';
    } else if (strength <= 3) {
      barColor = emerald.withOpacity(0.7);
      label = 'İyi';
    } else {
      barColor = emerald;
      label = 'Güçlü';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: TextSpan(
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: AppColors.darkSubtle,
                ),
                children: [
                  const TextSpan(text: 'Güç: '),
                  TextSpan(
                    text: label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: barColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(
            4,
            (index) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 3 ? 0 : 4),
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: index < strength
                        ? barColor
                        : barColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  int _calculateStrength(String password) {
    int score = 0;
    if (password.length >= 8) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;
    return score;
  }

  Widget _buildEmeraldChecklist(ThemeData theme) {
    final password = _passwordController.text;
    final emerald = theme.colorScheme.tertiary;

    final checks = {
      '8+ Karakter': password.length >= 8,
      'Büyük Harf': password.contains(RegExp(r'[A-Z]')),
      'Sayı': password.contains(RegExp(r'[0-9]')),
      'Özel Karakter': password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')),
    };

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 5,
      children: checks.entries
          .map(
            (entry) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  entry.value ? Icons.check_circle : Icons.circle_outlined,
                  size: 14,
                  color: entry.value ? emerald : AppColors.lightSubtle,
                ),
                const SizedBox(width: 6),
                Text(
                  entry.key,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: entry.value ? emerald : AppColors.lightSubtle,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )
          .toList(),
    );
  }
}

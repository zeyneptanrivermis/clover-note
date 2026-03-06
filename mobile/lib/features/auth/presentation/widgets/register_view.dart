import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../navigation/presentation/pages/main_wrapper.dart';

class RegisterView extends StatefulWidget {
  final VoidCallback onLogin;
  const RegisterView({super.key, required this.onLogin});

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

  void _handleSignUp() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MainWrapper()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor =
        theme.colorScheme.secondary; // Blue Branding for Register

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

        // Password Strength Indicator (Emerald Style)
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
              BoxShadow(
                color: primaryColor.withOpacity(0.25),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _handleSignUp,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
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
                   TextSpan(text: 'Kayıt olarak şunları kabul etmiş olursunuz: '),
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
    Function(String)? onChanged,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      onChanged: onChanged,
      keyboardType: keyboardType,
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
    final emerald = theme.colorScheme.tertiary;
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
                    text: 'Güçlü',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: emerald,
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
                    color: emerald,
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

  Widget _buildEmeraldChecklist(ThemeData theme) {
    final emerald = theme.colorScheme.tertiary;
    final items = [
      '8+ Karakter',
      'Büyük Harf',
      'Sayı',
      'Özel Karakter',
    ];
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 5,
      children: items
          .map(
            (item) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 14, color: emerald),
                const SizedBox(width: 6),
                Text(
                  item,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: emerald,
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

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/auth/presentation/widgets/password_strength_meter.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/features/auth/presentation/pages/complete_profile_page.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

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
      _showAlert('Kullanım koşullarını kabul etmelisiniz.', isError: true);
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
      _showAlert('Lütfen tüm alanları doldurun.', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showAlert('Şifreler eşleşmiyor.', isError: true);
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
        _showAlert(error, isError: true);
      }
    }
  }

  void _showAlert(String message, {bool isError = false}) {
    if (!mounted) return;
    CloverAlert.show(
      context,
      title: isError ? 'Hata' : 'Başarılı',
      message: message,
      type: isError ? CloverAlertType.error : CloverAlertType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Hesap Oluştur',
          style: GoogleFonts.outfit(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.brandPrimary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Akademik ağınızı oluşturmak için kayıt olun.',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.n600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: 'Ad',
                controller: _firstNameController,
                hintText: 'Adınız',
                labelColor: AppColors.brandPrimary,
                enabled: !authState.isLoading,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                label: 'Soyad',
                controller: _lastNameController,
                hintText: 'Soyadınız',
                labelColor: AppColors.brandPrimary,
                enabled: !authState.isLoading,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        AppTextField(
          label: 'Kullanıcı Adı',
          controller: _usernameController,
          hintText: '@kullanici',
          labelColor: AppColors.brandPrimary,
          prefixIcon: Icon(
            Icons.alternate_email,
            size: 20,
            color: AppColors.brandPrimary,
          ),
          enabled: !authState.isLoading,
        ),
        const SizedBox(height: 6),

        AppTextField(
          label: 'E-posta',
          controller: _emailController,
          hintText: 'isim@email.com',
          labelColor: AppColors.brandPrimary,
          prefixIcon: Icon(
            Icons.email_outlined,
            size: 20,
            color: AppColors.brandPrimary,
          ),
          keyboardType: TextInputType.emailAddress,
          enabled: !authState.isLoading,
        ),
        const SizedBox(height: 6),

        AppTextField(
          label: 'Şifre',
          controller: _passwordController,
          hintText: 'Minimum 6 karakter',
          labelColor: AppColors.brandPrimary,
          prefixIcon: Icon(
            Icons.lock_outline,
            size: 20,
            color: AppColors.brandPrimary,
          ),
          obscureText: !_isPasswordVisible,
          enabled: !authState.isLoading,
          onChanged: (_) => setState(() {}),
          suffixIcon: IconButton(
            icon: Icon(
              _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
              color: AppColors.n400,
              size: 20,
            ),
            onPressed: () =>
                setState(() => _isPasswordVisible = !_isPasswordVisible),
          ),
        ),
        PasswordStrengthMeter(password: _passwordController.text),
        const SizedBox(height: 6),

        AppTextField(
          label: 'Şifre Tekrar',
          controller: _confirmPasswordController,
          hintText: 'Şifrenizi tekrar girin',
          labelColor: AppColors.brandPrimary,
          prefixIcon: Icon(
            Icons.security_outlined,
            size: 20,
            color: AppColors.brandPrimary,
          ),
          obscureText: !_isConfirmPasswordVisible,
          enabled: !authState.isLoading,
          suffixIcon: IconButton(
            icon: Icon(
              _isConfirmPasswordVisible
                  ? Icons.visibility
                  : Icons.visibility_off,
              color: AppColors.n400,
              size: 20,
            ),
            onPressed: () => setState(
                () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
          ),
        ),
        const SizedBox(height: 10),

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
                  activeColor: AppColors.brandPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                  side: BorderSide(
                      color: AppColors.n300,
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
                      color: AppColors.n600,
                      height: 1.4,
                    ),
                      children: [
                        const TextSpan(text: 'Kullanım '),
                        TextSpan(
                          text: 'Koşullarını',
                          style: TextStyle(
                            color: AppColors.brandPrimary,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => _showTermsDialog(
                                  'Kullanım Koşulları',
                                  'CloverNote platformuna hoş geldiniz. Bu uygulamayı kullanarak, akademik dürüstlük ilkelerine uymayı, paylaşılan notların telif haklarına saygı göstermeyi ve topluluk kurallarını ihlal etmemeyi kabul etmiş sayılırsınız. Platform, sağlanan içeriklerin doğruluğu konusunda garanti vermez; sorumluluk kullanıcıya aittir.',
                                ),
                        ),
                        const TextSpan(text: ' ve '),
                        TextSpan(
                          text: 'Gizlilik Politikasını',
                          style: TextStyle(
                            color: AppColors.brandPrimary,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => _showTermsDialog(
                                  'Gizlilik Politikası',
                                  'Kişisel verileriniz, KVKK uyarınca CloverNote hizmetlerini sunmak, güvenliği sağlamak ve kullanıcı deneyimini iyileştirmek amacıyla işlenmektedir. E-posta adresiniz ve akademik bilgileriniz izniniz dışında üçüncü taraflarla paylaşılmaz. Verileriniz şifrelenmiş sunucularımızda güvenle saklanmaktadır.',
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

        const SizedBox(height: 12),
        AppButton(
          text: 'Kayıt Ol',
          onPressed: _handleRegister,
          isLoading: authState.isLoading,
        ),
      ],
    );
  }

  void _showTermsDialog(String title, String content) {
    CloverAlert.show(
      context,
      title: title,
      message: content,
      type: CloverAlertType.info,
      confirmText: 'Anladım',
    );
  }
}



import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/shared/ui/base/app_text_field.dart';
import 'package:mobile/shared/ui/base/app_button.dart';
import 'new_password_view.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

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
      _showAlert('Lütfen e-posta adresinizi girin.', isError: true);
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

    return Theme(
      data: Theme.of(context).copyWith(
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.n50,
      ),
      child: Scaffold(
        backgroundColor: AppColors.n50,
        body: SafeArea(
          child: Stack(
            children: [
              // Back Button
              Positioned(
                left: 8,
                top: 8,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: AppColors.brandPrimary, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Header Brand Text
                      Text(
                        'CloverNote',
                        style: GoogleFonts.outfit(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: AppColors.brandPrimary,
                          letterSpacing: -1.5,
                        ),
                      ),

                      const SizedBox(height: 48),

                      // Card Container
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                        decoration: BoxDecoration(
                          color: AppColors.n50,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: AppColors.n200.withOpacity(0.5),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.n900.withOpacity(0.03),
                              blurRadius: 40,
                              spreadRadius: 0,
                              offset: const Offset(0, 20),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Şifre Sıfırlama',
                              style: GoogleFonts.outfit(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'E-posta adresinizi girin, size şifre sıfırlama bağlantısı gönderelim.',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: AppColors.n600,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 32),
                            AppTextField(
                              label: 'E-posta',
                              controller: _emailController,
                              hintText: 'isim@email.com',
                              labelColor: AppColors.brandPrimary,
                              prefixIcon: const Icon(Icons.email_outlined,
                                  size: 20, color: AppColors.brandPrimary),
                              keyboardType: TextInputType.emailAddress,
                              enabled: !authState.isLoading,
                            ),
                            const SizedBox(height: 32),
                            AppButton(
                              text: 'Bağlantı Gönder',
                              onPressed: _handleSendResetLink,
                              isLoading: authState.isLoading,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../../shared/ui/components/app_otp_input.dart';
import '../../../../../shared/ui/components/app_button.dart';
import '../../../../../core/theme/app_colors.dart';
import 'new_password_view.dart';

class OtpVerificationView extends StatefulWidget {
  final String email;

  const OtpVerificationView({super.key, required this.email});

  @override
  State<OtpVerificationView> createState() => _OtpVerificationViewState();
}

class _OtpVerificationViewState extends State<OtpVerificationView> {
  bool _isLoading = false;
  String _otpCode = '';

  void _handleVerify() async {
    if (_otpCode.length < 4) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate network request
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      
      // Navigate to New Password View
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const NewPasswordView(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? Colors.white : AppColors.lightHeading,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(
              'Verify Your Email',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            RichText(
              text: TextSpan(
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
                  height: 1.5,
                ),
                children: [
                  const TextSpan(text: 'We\'ve sent a 4-digit verification code to your university email '),
                  TextSpan(
                    text: widget.email.isNotEmpty ? widget.email : 'alex***@edu.com',
                    style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            
            AppOtpInput(
              onCompleted: (code) {
                setState(() {
                  _otpCode = code;
                });
              },
            ),
            
            const SizedBox(height: 40),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '00',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(' : ', style: TextStyle(color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle)),
                      Text(
                        '45',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                       const SizedBox(width: 4),
                       Text(
                         'SEC',
                         style: theme.textTheme.bodySmall?.copyWith(
                           color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                           fontSize: 10,
                         ),
                       ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                   Text(
                    'Didn\'t receive the code? ',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
                      fontSize: 14,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // TODO: Resend code logic
                    },
                    child: Text(
                      'Resend Code',
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const Spacer(),
            
            AppButton(
              text: 'Verify & Proceed',
              icon: Icons.arrow_forward,
              onPressed: _handleVerify,
              isLoading: _isLoading,
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

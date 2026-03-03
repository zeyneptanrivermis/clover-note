import 'package:flutter/material.dart';
import 'package:mobile/shared/ui/components/app_otp_input.dart';
import 'package:mobile/shared/ui/components/app_button.dart';
import 'package:mobile/core/theme/app_colors.dart';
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
        MaterialPageRoute(builder: (context) => const NewPasswordView()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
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
            const Text(
              'Verify Your Email',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.lightBody,
                  height: 1.5,
                ),
                children: [
                  const TextSpan(
                    text:
                        'We\'ve sent a 4-digit verification code to your university email ',
                  ),
                  TextSpan(
                    text: widget.email.isNotEmpty
                        ? widget.email
                        : 'alex***@edu.com',
                    style: const TextStyle(color: AppColors.lightPrimary),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        '00',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(' : ', style: TextStyle(color: AppColors.lightBody)),
                      Text(
                        '45',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'SEC',
                        style: TextStyle(
                          color: AppColors.lightBody,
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
                  const Text(
                    'Didn\'t receive the code? ',
                    style: TextStyle(color: AppColors.lightBody, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () {
                      // TODO: Resend code logic
                    },
                    child: const Text(
                      'Resend Code',
                      style: TextStyle(
                        color: AppColors.lightPrimary,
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

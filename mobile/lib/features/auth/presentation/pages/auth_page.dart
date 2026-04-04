import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile/features/auth/presentation/views/login/login_view.dart';
import 'package:mobile/features/auth/presentation/views/register/register_view.dart';
import '../providers/auth_provider.dart';

import 'dart:ui';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  // 0 = Register, 1 = Login
  int _currentIndex = 1;

  void _onToggle(int index) {
    ref.read(authProvider.notifier).clearError();
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final bgColor = theme.scaffoldBackgroundColor;
    final cardColor = isDark ? const Color(0xFF1E2321) : AppColors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              height: 160, 
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    primaryColor.withOpacity(isDark ? 0.25 : 0.12),
                    primaryColor.withOpacity(isDark ? 0.05 : 0.02),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  _buildGlowCircle(
                    top: -60,
                    left: -30,
                    size: 200,
                    color: primaryColor.withOpacity(isDark ? 0.2 : 0.15),
                  ),
                  _buildGlowCircle(
                    bottom: -40,
                    right: -20,
                    size: 180,
                    color: primaryColor.withOpacity(isDark ? 0.15 : 0.1),
                  ),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.only(top: 20),
                      child: SvgPicture.asset(
                        isDark
                            ? 'assets/images/dark_mode.svg'
                            : 'assets/images/light_mode.svg',
                        height: 110,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, 20), 
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark
                              ? AppColors.white.withOpacity(0.12)
                              : AppColors.lightSurface,
                        ),
                        boxShadow: [
                          if (!isDark)
                            BoxShadow(
                              color: AppColors.darkSubtle.withOpacity(0.12),
                              blurRadius: 40,
                              offset: const Offset(0, 15),
                            )
                          else
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                        ],
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        child: _currentIndex == 1
                            ? Padding(
                                key: const ValueKey('Login'),
                                padding: const EdgeInsets.all(28),
                                child: LoginView(
                                  onSignUp: () => _onToggle(0),
                                ), 
                              )
                            : Padding(
                                key: const ValueKey('Register'),
                                padding: const EdgeInsets.all(28),
                                child: RegisterView(
                                  onLogin: () => _onToggle(1),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    if (_currentIndex == 1)
                    _buildFooterSwitcher(
                      "HesabÄ±nÄ±z yok mu?",
                      "KayÄ±t Ol",
                      () => _onToggle(0),
                      primaryColor,
                      isDark,
                    )
                    else if (_currentIndex == 0)
                    _buildFooterSwitcher(
                      "Zaten bir hesabÄ±nÄ±z var mÄ±?",
                      "GiriÅŸ Yap",
                      () => _onToggle(1),
                      primaryColor,
                      isDark,
                    ),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowCircle({
    double? top,
    double? left,
    double? bottom,
    double? right,
    required double size,
    required Color color,
  }) {
    return Positioned(
      top: top,
      left: left,
      bottom: bottom,
      right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color,
              blurRadius: 100, 
              spreadRadius: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterSwitcher(
    String text,
    String action,
    VoidCallback onTap,
    Color primary,
    bool isDark,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          text,
          style: GoogleFonts.inter(
            color: isDark ? AppColors.darkBody : AppColors.lightBody,
            fontSize: 15,
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onTap,
          child: Text(
            action,
            style: GoogleFonts.inter(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}










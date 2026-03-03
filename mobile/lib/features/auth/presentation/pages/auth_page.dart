import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../widgets/login_view.dart';
import '../widgets/register_view.dart';
import 'dart:ui';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  // 0 = Register, 1 = Login
  int _currentIndex = 1;

  void _onToggle(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final primaryColor = AppColors.lightPrimary;

    final bgColor = isDark
        ? AppColors.darkBackground
        : (_currentIndex == 1 ? AppColors.lightBackground : AppColors.lightSurface);

    final cardColor = theme.cardTheme.color ??
        (isDark ? AppColors.lightHeading : Colors.white);

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              height: 260, 
              width: double.infinity,
              color: primaryColor.withOpacity(isDark ? 0.15 : 0.08),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  _buildGlowCircle(
                    top: -50,
                    left: -50,
                    size: 180,
                    color: primaryColor.withOpacity(0.3),
                  ),
                  _buildGlowCircle(
                    bottom: -20,
                    right: -40,
                    size: 220,
                    color: primaryColor.withOpacity(0.2),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40), 
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.auto_stories,
                            color: Colors.white,
                            size: 34,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'CloverNote',
                          style: theme.textTheme.headlineLarge?.copyWith(
                            color: primaryColor,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ],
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
                              ? Colors.white.withOpacity(0.12)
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
                              color: Colors.black.withOpacity(0.2),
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
                                child: LoginView(onSignUp: () {}), 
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

                    _buildFooterSwitcher(
                      _currentIndex == 1
                          ? "Hesabınız yok mu?"
                          : "Zaten bir hesabınız var mı?",
                      _currentIndex == 1 ? "Kayıt Ol" : "Giriş Yap",
                      () => _onToggle(_currentIndex == 1 ? 0 : 1),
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
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile/features/auth/presentation/views/login/login_view.dart';
import 'package:mobile/features/auth/presentation/views/register/register_view.dart';
import '../providers/auth_provider.dart';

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
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                            child: _buildTabBar(isDark, primaryColor),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 350),
                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.04, 0),
                                    end: Offset.zero,
                                  ).animate(CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.easeOut,
                                  )),
                                  child: child,
                                ),
                              );
                            },
                            child: _currentIndex == 1
                                ? Padding(
                                    key: const ValueKey('Login'),
                                    padding: const EdgeInsets.all(24),
                                    child: LoginView(
                                      onSignUp: () => _onToggle(0),
                                    ),
                                  )
                                : Padding(
                                    key: const ValueKey('Register'),
                                    padding: const EdgeInsets.all(24),
                                    child: RegisterView(
                                      onLogin: () => _onToggle(1),
                                    ),
                                  ),
                          ),
                        ],
                      ),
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

  Widget _buildTabBar(bool isDark, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.n800 : AppColors.n100,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _buildTab('Giriş Yap', 1, isDark),
          _buildTab('Kayıt Ol', 0, isDark),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index, bool isDark) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onToggle(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? AppColors.n700 : AppColors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.black.withOpacity(isDark ? 0.3 : 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? (isDark ? AppColors.white : AppColors.n900)
                  : (isDark ? AppColors.n500 : AppColors.n500),
            ),
          ),
        ),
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
}

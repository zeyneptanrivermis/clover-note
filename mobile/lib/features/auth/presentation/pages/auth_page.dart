import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/auth/presentation/views/login/login_view.dart';
import 'package:mobile/features/auth/presentation/views/register/register_view.dart';
import 'package:mobile/shared/ui/domain/note/filter_chip_list.dart';
import '../providers/auth_provider.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  // 0 = Login, 1 = Register
  int _currentIndex = 0;

  void _onToggle(int index) {
    ref.read(authProvider.notifier).clearError();
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Theme(
      data: Theme.of(context).copyWith(
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.n50,
        colorScheme: Theme.of(context).colorScheme.copyWith(
          primary: AppColors.brandPrimary,
          surface: AppColors.white,
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.n50,
        body: SafeArea(
          child: Center(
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

                  const SizedBox(height: 24),

                  // Tab Selector
                  _buildAuthTabs(),

                  const SizedBox(height: 20),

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
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _currentIndex == 0
                          ? LoginView(
                              key: const ValueKey('Login'),
                              onSignUp: () => _onToggle(1),
                            )
                          : RegisterView(
                              key: const ValueKey('Register'),
                              onLogin: () => _onToggle(0),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthTabs() {
    final tabs = ['Giriş Yap', 'Kayıt Ol'];
    final icons = [Icons.login_rounded, Icons.person_add_rounded];
    
    return FilterChipList(
      filters: tabs,
      icons: icons,
      initialValue: tabs[_currentIndex],
      onSelected: (val) {
        _onToggle(tabs.indexOf(val));
      },
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/services/services.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/core/services/signalr_service.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  bool _isChecking = true;
  bool _isAuthenticated = false;
  bool _isAnimationFinished = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // 1. Görsel animasyon süresi (1.5 saniye)
    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _isAnimationFinished = true;
        });
        _handleNavigation();
      }
    });

    // 2. Yetkilendirme kontrolü (Token check) via Repository
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.hasValidToken();
    
    final bool isLoggedIn = result.fold((_) => false, (valid) => valid);

    if (isLoggedIn) {
      await ref.read(authProvider.notifier).loadUserFromStorage();
      SignalRService.instance.connect();
    }

    if (mounted) {
      setState(() {
        _isAuthenticated = isLoggedIn;
        _isChecking = false;
      });
      _handleNavigation();
    }
  }

  void _handleNavigation() {
    // Hem animasyon bitmiş olmalı hem de veri kontrolü tamamlanmış olmalı
    if (_isAnimationFinished && !_isChecking) {
      final targetRoute = _isAuthenticated ? AppRouter.home : AppRouter.auth;
      Navigator.pushNamedAndRemoveUntil(context, targetRoute, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white, // Custom theme value can be used
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/images/dark_mode.svg', 
              height: 180,
              fit: BoxFit.contain,
              placeholderBuilder: (context) => const Icon(
                Icons.school, 
                size: 100, 
                color: Color(0xFF6366F1), // Primary brand color
              ),
            ),
            if (_isChecking || !_isAnimationFinished)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}










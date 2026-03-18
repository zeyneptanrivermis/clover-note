import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinish;

  const SplashScreen({super.key, required this.onFinish});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Animasyon yok, sadece 1.5 saniye bekletip geçiyoruz
    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        widget.onFinish();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground, // Beyaz arka plan
      body: Center(
        child: SvgPicture.asset(
          'assets/images/light_mode.svg',
          height: 180, // Logo boyutu
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

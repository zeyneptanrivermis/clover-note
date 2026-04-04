import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class WrappedIntroScreen extends StatelessWidget {
  final bool isDark;
  const WrappedIntroScreen({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark 
              ? [AppColors.darkBackground, const Color(0xFF1E3A1E)] 
              : [const Color(0xFF74a174), const Color(0xFF4a6b4a)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              // Main Headline
              const Text(
                '2025:',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  color: AppColors.white,
                  height: 1.1,
                ),
              ),
              const Text(
                'Senin\nAkademik\nYolculuÄŸun',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFa2d1a2), // clover brand color
                  height: 1.1,
                ),
              ),
              const Spacer(),
              
              // Stats Cards
              _buildStatCard(
                title: 'TOPLAM ODAKLANMA',
                value: '482 Saat\nÃ‡alÄ±ÅŸma',
                icon: Icons.access_time_rounded,
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                title: 'TOPLULUK KATKISI',
                value: '124 Not PaylaÅŸtÄ±n',
                icon: Icons.note_add_rounded,
              ),
              
              const SizedBox(height: 48),
              // Share Button
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.share_rounded, color: isDark ? const Color(0xFF4a6b4a) : const Color(0xFF4a6b4a), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'PaylaÅŸ',
                      style: TextStyle(
                        color: isDark ? const Color(0xFF4a6b4a) : const Color(0xFF4a6b4a),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({required String title, required String value, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.white.withOpacity(0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFFa2d1a2), size: 24),
          ),
        ],
      ),
    );
  }
}










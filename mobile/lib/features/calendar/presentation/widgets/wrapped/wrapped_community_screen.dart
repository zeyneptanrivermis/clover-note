import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class WrappedCommunityScreen extends StatelessWidget {
  final bool isDark;
  const WrappedCommunityScreen({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? const Color(0xFF2C432C) : const Color(0xFF74a174),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background soft shapes
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E3A1E) : const Color(0xFF5d855d),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Favori\nTopluluÄŸun',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: AppColors.white.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        // Avatar placeholder
                        Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.white.withOpacity(0.2),
                                border: Border.all(color: AppColors.white.withOpacity(0.4), width: 4),
                              ),
                              child: const Icon(Icons.calculate_rounded, size: 60, color: AppColors.white),
                            ),
                            Transform.translate(
                              offset: const Offset(0, 10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.1),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  '2.4K Ãœye',
                                  style: TextStyle(
                                    color: isDark ? const Color(0xFF2C432C) : const Color(0xFF5d855d),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          'Matematik TopluluÄŸu',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'AKADEMÄ°K DÄ°NAMÄ°KLER',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                            color: AppColors.white.withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          width: 48,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.white.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 24),
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 18,
                              color: AppColors.white,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              TextSpan(text: 'Burada en Ã§ok vakit geÃ§irdin ve '),
                              TextSpan(
                                text: '45 tartÄ±ÅŸmaya',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              TextSpan(text: ' katÄ±ldÄ±n.'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 80), // bottom space
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}










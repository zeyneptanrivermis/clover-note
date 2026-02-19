import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ProfileInfoSection extends StatelessWidget {
  const ProfileInfoSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Avatar with Badge
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppColors.bgDarkSecondary, // Or a specific gradient border if desired
                shape: BoxShape.circle,
              ),
              child: const CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage('https://i.pravatar.cc/300'), // Placeholder
                backgroundColor: AppColors.bgDarkSecondary,
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Name & Handle
        const Text(
          'Alex Rivers',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          '@arivers_cs',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 12),

        // University Info
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school, size: 16, color: AppColors.primaryBlue),
            const SizedBox(width: 8),
            Text(
              'Stanford Üniversitesi  •  Bilgisayar Mühendisliği',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Bio
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.0),
          child: Text(
            '3. Sınıf Bilgisayar Mühendisliği öğrencisi. Kalkülüs III ve Yapay Zeka notlarımı paylaşıyorum. Finallerde herkese başarılar! 📚✨',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary, // Or slightly Off-white
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Share Button
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 32),
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              padding: const EdgeInsets.symmetric(vertical: 16),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              shadowColor: AppColors.primaryBlue.withOpacity(0.4),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Profili Paylaş',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.share, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

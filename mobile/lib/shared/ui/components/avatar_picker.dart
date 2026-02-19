import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AvatarPicker extends StatelessWidget {
  final VoidCallback onTap;
  final ImageProvider? image;

  const AvatarPicker({
    super.key,
    required this.onTap,
    this.image,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.bgDarkSecondary,
                    border: Border.all(color: AppColors.borderColor),
                    image: image != null
                        ? DecorationImage(image: image!, fit: BoxFit.cover)
                        : null,
                  ),
                  child: image == null
                      ? const Icon(
                          Icons.person_rounded,
                          size: 48,
                          color: AppColors.textSecondary,
                        )
                      : null,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.bgDarkPrimary, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Upload profile photo',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

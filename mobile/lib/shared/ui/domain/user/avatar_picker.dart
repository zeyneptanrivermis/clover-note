import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class AvatarPicker extends StatelessWidget {
  final VoidCallback onTap;
  final String? avatarUrl;
  final String? localPath;

  const AvatarPicker({
    super.key,
    required this.onTap,
    this.avatarUrl,
    this.localPath,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Main Circle
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lightSurface,
                    border: Border.all(
                      color: AppColors.lightBorder,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.n950.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: _buildAvatarImage(),
                  ),
                ),
                // Camera Icon Overlay
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.successPrimary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.n0,
                        width: 3,
                      ),
                    ),
                    child: Icon(
                      Icons.camera_alt_rounded,
                      size: 20,
                      color: AppColors.n0,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'AVATAR SEÇ',
              style: TextStyle(
                color: AppColors.lightSubtle,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarImage() {
    if (localPath != null) {
      if (kIsWeb) {
        return Image.network(
          localPath!,
          fit: BoxFit.cover,
        );
      }
      return Image.file(
        File(localPath!),
        fit: BoxFit.cover,
      );
    }
    
    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      return Image.network(
        avatarUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    }

    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return const Icon(
      Icons.add_rounded,
      size: 40,
      color: AppColors.lightSubtle,
    );
  }
}











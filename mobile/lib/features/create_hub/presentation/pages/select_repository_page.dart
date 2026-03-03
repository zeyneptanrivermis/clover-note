import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class SelectRepositoryPage extends StatelessWidget {
  const SelectRepositoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final subtleColor = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: headingColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'DEPO SEÇ',
          style: TextStyle(
            color: headingColor,
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open_rounded, size: 64, color: subtleColor.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(
              'Henüz depo bulunmuyor',
              style: TextStyle(color: headingColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Not eklemek için önce bir depo oluşturun',
              style: TextStyle(color: subtleColor, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

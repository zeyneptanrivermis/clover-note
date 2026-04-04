import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class ApplicationSuccessPage extends StatelessWidget {
  const ApplicationSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final primaryAccent = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final subtleColor = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.close, color: headingColor),
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Illustration Cluster
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryAccent.withOpacity(0.1),
                    ),
                  ),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryAccent.withOpacity(0.2),
                    ),
                    child: Icon(
                      Icons.school_rounded,
                      color: primaryAccent,
                      size: 40,
                    ),
                  ),
                  const Positioned(
                    top: 0,
                    right: 0,
                    child: Text('ğŸ‰', style: TextStyle(fontSize: 24)),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.greenAccent : Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.check, size: 12, color: isDark ? AppColors.black : AppColors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              Text(
                'BaÅŸvuru GÃ¶nderildi ğŸ‰',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: headingColor,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Yeni bir topluluk baÅŸlatma isteÄŸiniz inceleniyor. 24 saat iÃ§inde sizi bilgilendireceÄŸiz.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: subtleColor,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 64),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    'Ana Sayfaya DÃ¶n',
                    style: TextStyle(
                      color: isDark ? AppColors.black : AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}










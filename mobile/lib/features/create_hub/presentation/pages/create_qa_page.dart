import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';

class CreateQAPage extends StatefulWidget {
  const CreateQAPage({super.key});

  @override
  State<CreateQAPage> createState() => _CreateQAPageState();
}

class _CreateQAPageState extends State<CreateQAPage> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final primaryAccent = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final subtleColor = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Sorunuz', subtleColor),
            _buildTextField(hint: 'Neye yardÄ±ma ihtiyacÄ±nÄ±z var?', cardColor: cardColor, headingColor: headingColor, borderColor: borderColor),
            const SizedBox(height: 20),

            _buildLabel('DetaylÄ± AÃ§Ä±klama (Ä°steÄŸe baÄŸlÄ±)', subtleColor),
            _buildTextField(hint: 'Daha iyi yanÄ±tlar almak iÃ§in daha fazla detay ekleyin...', maxLines: 5, cardColor: cardColor, headingColor: headingColor, borderColor: borderColor),
            const SizedBox(height: 24),

            // Tip Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryAccent.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline_rounded, color: primaryAccent, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Net detaylar ve kod/matematik parÃ§acÄ±klarÄ± iÃ§eren sorular %50 daha fazla yanÄ±t alÄ±r.',
                      style: TextStyle(
                        color: headingColor,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Soruyu GÃ¶nder',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.black : AppColors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.help_outline_rounded, color: isDark ? AppColors.black : AppColors.white, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 2,
        isHubOpen: true,
        onTap: (index) {
          if (index != 2) Navigator.pop(context);
        },
        onAddTap: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTextField({required String hint, int maxLines = 1, required Color cardColor, required Color headingColor, required Color borderColor}) {
    return TextField(
      maxLines: maxLines,
      style: TextStyle(color: headingColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: headingColor.withOpacity(0.2)),
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: borderColor.withOpacity(0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: borderColor.withOpacity(0.5)),
        ),
        contentPadding: const EdgeInsets.all(18),
      ),
    );
  }
}










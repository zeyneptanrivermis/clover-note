import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';

class CreateNewsPage extends StatefulWidget {
  const CreateNewsPage({super.key});

  @override
  State<CreateNewsPage> createState() => _CreateNewsPageState();
}

class _CreateNewsPageState extends State<CreateNewsPage> {
  bool _isPublic = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final bodyColor = isDark ? AppColors.darkBody : AppColors.lightBody;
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
            // Header Image Placeholder
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: headingColor.withOpacity(0.05)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, color: subtleColor.withOpacity(0.5), size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'Kapak Görseli Ekle',
                    style: TextStyle(
                      color: subtleColor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildLabel('Başlık', subtleColor),
            _buildTextField(hint: 'Akılda kalıcı bir başlık girin...', cardColor: cardColor, headingColor: headingColor, borderColor: borderColor),
            const SizedBox(height: 20),

            _buildLabel('İçerik', subtleColor),
            _buildTextField(hint: 'Toplulukta neler oluyor?', maxLines: 5, cardColor: cardColor, headingColor: headingColor, borderColor: borderColor),
            const SizedBox(height: 24),

            // Visibility Selector
            _buildVisibilitySelector(cardColor: cardColor, headingColor: headingColor, primaryAccent: primaryAccent, subtleColor: subtleColor, isDark: isDark),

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
                      'Haberi Yayınla',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.black : AppColors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.send_rounded, color: isDark ? AppColors.black : AppColors.white, size: 20),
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

  Widget _buildVisibilitySelector({required Color cardColor, required Color headingColor, required Color primaryAccent, required Color subtleColor, required bool isDark}) {
    return Column(
      children: [
        _buildVisibilityCard(
          label: 'Halka Açık Haber',
          subtitle: 'CloverNote\'daki herkes tarafından görülebilir',
          icon: Icons.public_rounded,
          isSelected: _isPublic,
          onTap: () => setState(() => _isPublic = true),
          cardColor: cardColor,
          headingColor: headingColor,
          primaryAccent: primaryAccent,
          subtleColor: subtleColor,
          isDark: isDark,
        ),
        const SizedBox(height: 12),
        _buildVisibilityCard(
          label: 'Sadece Topluluk',
          subtitle: 'Sadece bu topluluğun üyeleri görebilir',
          icon: Icons.groups_rounded,
          isSelected: !_isPublic,
          onTap: () => setState(() => _isPublic = false),
          cardColor: cardColor,
          headingColor: headingColor,
          primaryAccent: primaryAccent,
          subtleColor: subtleColor,
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildVisibilityCard({
    required String label,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color cardColor,
    required Color headingColor,
    required Color primaryAccent,
    required Color subtleColor,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? primaryAccent.withOpacity(isDark ? 0.15 : 0.08) : cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? primaryAccent : primaryAccent.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: primaryAccent.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? primaryAccent : (isDark ? AppColors.n800 : AppColors.n100),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: isSelected ? (isDark ? AppColors.black : Colors.white) : (isDark ? AppColors.n400 : AppColors.n600), size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(color: headingColor, fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: subtleColor.withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: primaryAccent, size: 24),
          ],
        ),
      ),
    );
  }
}










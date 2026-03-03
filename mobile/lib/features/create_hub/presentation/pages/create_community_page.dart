import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/widgets/custom_app_bar.dart';
import 'package:mobile/shared/ui/widgets/custom_bottom_nav_bar.dart';
import 'application_success_page.dart';

class CreateCommunityPage extends StatefulWidget {
  const CreateCommunityPage({super.key});

  @override
  State<CreateCommunityPage> createState() => _CreateCommunityPageState();
}

class _CreateCommunityPageState extends State<CreateCommunityPage> {
  bool _isPublic = true;
  String _selectedCategory = 'Genel';
  String? _selectedUniversity;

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
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Topluluk Oluştur',
              style: TextStyle(
                color: headingColor,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bir hub başlatmak için başvuru gönderin',
              style: TextStyle(
                color: subtleColor,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('TOPLULUK ADI', subtleColor),
                  _buildTextField(hint: 'Örn: Robotik ve Yapay Zeka', headingColor: headingColor, borderColor: borderColor, isDark: isDark),
                  const SizedBox(height: 24),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildLabel('AÇIKLAMA', subtleColor),
                      Text(
                        '0/500',
                        style: TextStyle(color: subtleColor, fontSize: 12),
                      ),
                    ],
                  ),
                  _buildTextField(
                    hint: 'Grup üyeleri için açıklama...',
                    maxLines: 4,
                    headingColor: headingColor,
                    borderColor: borderColor,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('KATEGORİ', subtleColor),
                            _buildDropdown(['Genel', 'Mühendislik', 'Tıp', 'Sanat', 'Sosyal Bilimler'], cardColor, headingColor, borderColor),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('ÜNİVERSİTE (İSTEĞE BAĞLI)', subtleColor),
                            _buildDropdown(['Belirtilmemiş', 'İTÜ', 'ODTÜ', 'Boğaziçi', 'Koç'], cardColor, headingColor, borderColor),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  _buildToggleCard(cardColor, headingColor, primaryAccent, subtleColor, borderColor),
                  const SizedBox(height: 24),

                  _buildLabel('OLUŞTURMA NEDENİ', subtleColor),
                  _buildTextField(
                    hint: 'Neden bu topluluğu oluşturmak istiyorsunuz?',
                    maxLines: 3,
                    headingColor: headingColor,
                    borderColor: borderColor,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ApplicationSuccessPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  'Başvuruyu Gönder',
                  style: TextStyle(
                    color: isDark ? Colors.black : Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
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
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTextField({required String hint, int maxLines = 1, required Color headingColor, required Color borderColor, required bool isDark}) {
    return TextField(
      maxLines: maxLines,
      style: TextStyle(color: headingColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: headingColor.withOpacity(0.1)),
        filled: true,
        fillColor: isDark ? const Color(0xFF161A17) : Colors.grey.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary, width: 2),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildDropdown(List<String> items, Color cardColor, Color headingColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF161A17) : Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.first,
          dropdownColor: cardColor,
          icon: Icon(Icons.keyboard_arrow_down, color: headingColor),
          style: TextStyle(color: headingColor),
          onChanged: (String? newValue) {},
          items: items.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildToggleCard(Color cardColor, Color headingColor, Color primaryAccent, Color subtleColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF161A17) : Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Açık Topluluk',
                  style: TextStyle(color: headingColor, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Herkes bulabilir ve katılabilir',
                  style: TextStyle(color: subtleColor, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch(
            value: _isPublic,
            activeColor: primaryAccent,
            onChanged: (val) => setState(() => _isPublic = val),
          ),
        ],
      ),
    );
  }
}

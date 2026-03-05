import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/widgets/custom_app_bar.dart';
import 'package:mobile/shared/ui/widgets/custom_bottom_nav_bar.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';

class CreateRepositoryPage extends StatefulWidget {
  const CreateRepositoryPage({super.key});

  @override
  State<CreateRepositoryPage> createState() => _CreateRepositoryPageState();
}

class _CreateRepositoryPageState extends State<CreateRepositoryPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _visibility = 'Açık'; // Public
  bool _allowContributors = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final primaryAccent = Colors.teal; // Using Teal for Repository-related UI
    final subtleColor = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: -1,
        isHubOpen: false,
        onTap: (index) {
          Navigator.popUntil(context, (route) => route.isFirst);
          MainWrapper.globalKey.currentState?.switchToTab(index);
        },
        onAddTap: () {
          Navigator.popUntil(context, (route) => route.isFirst);
          MainWrapper.globalKey.currentState?.openHub();
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Text(
                    'Depo Oluştur',
                    style: TextStyle(
                      color: headingColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belgelerinizi ve çalışma materyallerinizi düzenleyin',
                    style: TextStyle(
                      color: subtleColor,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            _buildLabel('Depo Adı *', subtleColor),
            _buildTextField(
              controller: _nameController,
              hint: 'Örn: İleri Kalkülüs-2024',
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
            ),
            const SizedBox(height: 20),

            _buildLabel('Açıklama (İsteğe bağlı)', subtleColor),
            _buildTextField(
              controller: _descriptionController,
              hint: 'Bu depo ne için?',
              maxLines: 3,
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
            ),
            const SizedBox(height: 24),

            _buildLabel('Görünürlük', subtleColor),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: headingColor.withOpacity(0.05)),
              ),
              child: Row(
                children: [
                  _buildVisibilityOption('Açık', primaryAccent),
                  _buildVisibilityOption('Gizli', primaryAccent),
                  _buildVisibilityOption('Topluluk', primaryAccent),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildLabel('Etiketler', subtleColor),
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: headingColor.withOpacity(0.05)),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                   _buildTag('kalkülüs', primaryAccent),
                   _buildTag('notlar', primaryAccent),
                   ActionChip(
                     label: Text('+', style: TextStyle(color: primaryAccent)),
                     onPressed: () {},
                     backgroundColor: primaryAccent.withOpacity(0.1),
                     side: BorderSide.none,
                   ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Allow Contributors Toggle
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: headingColor.withOpacity(0.05)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: headingColor.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.group_add_rounded, color: primaryAccent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Katılımcılara İzin Ver',
                          style: TextStyle(
                            color: headingColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'KİTLE KAYNAKLI NOTLAR',
                          style: TextStyle(
                            color: subtleColor.withOpacity(0.5),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _allowContributors,
                    activeColor: primaryAccent,
                    onChanged: (val) => setState(() => _allowContributors = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  elevation: 0,
                ),
                child: Text(
                  'Depo Oluştur',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.black : Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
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
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    required Color cardColor,
    required Color headingColor,
    required Color borderColor,
  }) {
    return TextField(
      controller: controller,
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

  Widget _buildVisibilityOption(String label, Color primaryAccent) {
    final isSelected = _visibility == label;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _visibility = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primaryAccent : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? (isDark ? Colors.black : Colors.white) : Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.4),
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color primaryAccent) {
    return Chip(
      label: Text('#$text', style: TextStyle(color: primaryAccent, fontSize: 12, fontWeight: FontWeight.bold)),
      backgroundColor: primaryAccent.withOpacity(0.1),
      side: BorderSide.none,
      deleteIcon: Icon(Icons.close, color: primaryAccent, size: 14),
      onDeleted: () {},
    );
  }
}

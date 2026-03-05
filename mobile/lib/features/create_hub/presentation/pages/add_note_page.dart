import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/widgets/custom_app_bar.dart';
import 'package:mobile/shared/ui/widgets/custom_bottom_nav_bar.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'select_repository_page.dart';

class AddNotePage extends StatefulWidget {
  final String? selectedRepository;
  const AddNotePage({super.key, this.selectedRepository});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _visibility = 'Varsayılan';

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
                    'Not Ekle',
                    style: TextStyle(
                      color: headingColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Yeni bir çalışma materyali yükle veya oluştur',
                    style: TextStyle(
                      color: subtleColor,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Repository Context Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.teal.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.folder_rounded, color: Colors.teal, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YÜKLENEN DEPO',
                          style: TextStyle(
                            color: subtleColor.withOpacity(0.5),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          widget.selectedRepository ?? 'Depo seçilmedi',
                          style: TextStyle(
                            color: headingColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Değiştir', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildLabel('Not Başlığı *', subtleColor),
            _buildTextField(
              controller: _titleController,
              hint: 'Örn: Maxwell Denklemleri İncelemesi',
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
            ),
            const SizedBox(height: 24),

            _buildLabel('Dosya Yükle', subtleColor),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: headingColor.withOpacity(0.05)),
              ),
              child: Column(
                children: [
                  // Upload Progress Simulation
                  Row(
                    children: [
                      const Icon(Icons.picture_as_pdf_rounded, color: Colors.teal, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('ders_notlari_v1.pdf', style: TextStyle(color: headingColor, fontSize: 13, fontWeight: FontWeight.bold)),
                                Text('%75', style: TextStyle(color: subtleColor, fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: 0.75,
                                backgroundColor: headingColor.withOpacity(0.05),
                                valueColor: const AlwaysStoppedAnimation<Color>(Colors.teal),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.close, color: subtleColor.withOpacity(0.5), size: 20),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildLabel('Not Yaz (Opsiyonel)', subtleColor),
            _buildTextField(
              controller: _descriptionController,
              hint: 'İçerik hakkında kısa bilgi veya ek notlar...',
              maxLines: 4,
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
            ),
            const SizedBox(height: 32),

            // Tags Section
            _buildLabel('Etiketler', subtleColor),
            Wrap(
              spacing: 8,
              children: [
                _buildTag('fizik', primaryAccent),
                _buildTag('elektromanyetizma', primaryAccent),
                ActionChip(
                  label: const Text('+', style: TextStyle(color: Colors.teal)),
                  onPressed: () {},
                  backgroundColor: Colors.teal.withOpacity(0.1),
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Visibility Section
            _buildLabel('Görünürlük Üstüne Yazma', subtleColor),
            DropdownButtonFormField<String>(
              value: _visibility,
              dropdownColor: cardColor,
              decoration: InputDecoration(
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
              items: ['Varsayılan', 'Açık', 'Gizli'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value, style: TextStyle(color: headingColor)),
                );
              }).toList(),
              onChanged: (val) => setState(() => _visibility = val!),
            ),
            const SizedBox(height: 40),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                   Navigator.popUntil(context, (route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  elevation: 0,
                ),
                child: Text(
                  'Notu Yayınla',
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

  Widget _buildTag(String label, Color primary) {
    return Chip(
      label: Text('#$label', style: TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.bold)),
      backgroundColor: primary.withOpacity(0.1),
      side: BorderSide.none,
      deleteIcon: Icon(Icons.close, size: 14, color: primary),
      onDeleted: () {},
    );
  }
}

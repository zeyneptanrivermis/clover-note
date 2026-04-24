import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/features/repository/domain/models/create_repository_request.dart';
import 'package:mobile/features/repository/presentation/providers/repository_provider.dart';
import 'package:mobile/shared/ui/widgets/visibility_selector.dart';

class CreateRepositoryPage extends ConsumerStatefulWidget {
  const CreateRepositoryPage({super.key});

  @override
  ConsumerState<CreateRepositoryPage> createState() =>
      _CreateRepositoryPageState();
}

class _CreateRepositoryPageState extends ConsumerState<CreateRepositoryPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  VisibilityType _visibility = VisibilityType.public;
  Color _selectedColor = const Color(0xFF00A389); // Deep Emerald
  final List<Color> _availableColors = [
    const Color(0xFF00A389), // Deep Emerald
    const Color(0xFF585CE5), // Sophisticated Indigo
    const Color(0xFFE94560), // Modern Crimson
    const Color(0xFFF5A623), // Premium Amber
    const Color(0xFF00B8D9), // Sophisticated Cyan
    const Color(0xFF455A64), // Premium Slate
    const Color(0xFF6D4C41), // Deep Umber
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Depo adı boş olamaz.')),
      );
      return;
    }

    final result = await ref.read(repositoryProvider.notifier).createRepository(
          CreateRepositoryRequest(
            name: name,
            description: _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
            visibility: _visibility,
            color: '#${_selectedColor.value.toRadixString(16).substring(2).toUpperCase()}',
          ),
        );

    if (!mounted) return;

    if (result != null) {
      Navigator.pop(context);
    } else {
      final error = ref.read(repositoryProvider).actionError;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Depo oluşturulamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final primaryAccent = AppColors.brandPrimary;
    final subtleColor = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final isLoading = ref.watch(repositoryProvider).isLoading;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: -1,
        isHubOpen: false,
        onTap: (index) {
          if (Navigator.of(context).canPop()) {
            Navigator.popUntil(context, (route) => route.isFirst);
          }
          MainWrapper.globalKey.currentState?.switchToTab(index);
        },
        onAddTap: () {
          if (Navigator.of(context).canPop()) {
            Navigator.popUntil(context, (route) => route.isFirst);
          }
          MainWrapper.globalKey.currentState?.openHub();
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            Center(
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: _selectedColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _selectedColor.withOpacity(0.2), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: _selectedColor.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(Icons.folder_rounded, color: _selectedColor, size: 40),
              ),
            ),
            const SizedBox(height: 32),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Belgelerinizi ve çalışma materyallerinizi düzenleyin.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: headingColor.withOpacity(0.8),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            const SizedBox(height: 40),

            _buildLabel('DEPO ADI', headingColor),
            _buildTextField(
              controller: _nameController,
              hint: '',
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
              isDark: isDark,
            ),
            const SizedBox(height: 24),

            _buildLabel('AÇIKLAMA', headingColor),
            _buildTextField(
              controller: _descriptionController,
              hint: '',
              maxLines: 3,
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
              isDark: isDark,
            ),
            const SizedBox(height: 24),

            _buildLabel('GÖRÜNÜRLÜK', headingColor),
            VisibilitySelector(
              currentVisibility: _visibility,
              activeColor: AppColors.brandPrimary,
              onVisibilityChanged: (val) => setState(() => _visibility = val),
            ),
            const SizedBox(height: 32),

            const SizedBox(height: 16),
            SizedBox(
              height: 60,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                itemCount: _availableColors.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final color = _availableColors[index];
                  final isSelected = _selectedColor == color;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = color),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      width: isSelected ? 52 : 44,
                      height: isSelected ? 52 : 44,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected 
                          ? Border.all(color: Colors.white, width: 3)
                          : Border.all(color: color.withOpacity(0.1), width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(isSelected ? 0.6 : 0.1),
                            blurRadius: isSelected ? 16 : 6,
                            offset: Offset(0, isSelected ? 8 : 3),
                          ),
                        ],
                      ),
                      child: isSelected 
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 24) 
                        : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 48),

            Center(
              child: SizedBox(
                width: 220,
                height: 54,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                    shadowColor: AppColors.brandPrimary.withOpacity(0.3),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Depo Oluştur',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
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
          color: color.withOpacity(0.8),
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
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
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(
          color: headingColor,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        cursorColor: AppColors.brandPrimary,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: headingColor.withOpacity(0.4)),
          filled: true,
          fillColor: Colors.transparent,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.brandPrimary.withOpacity(0.4)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.brandPrimary.withOpacity(0.4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.brandPrimary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }

}

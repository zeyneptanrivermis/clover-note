import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/features/repository/domain/models/create_repository_request.dart';
import 'package:mobile/features/repository/presentation/providers/repository_provider.dart';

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
    final primaryAccent = Colors.teal;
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
                    style: TextStyle(color: subtleColor, fontSize: 14),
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
                  _buildVisibilityOption(VisibilityType.public.toDisplayString(), VisibilityType.public, primaryAccent, headingColor, isDark),
                  _buildVisibilityOption(VisibilityType.private.toDisplayString(), VisibilityType.private, primaryAccent, headingColor, isDark),
                  _buildVisibilityOption(VisibilityType.followersOnly.toDisplayString(), VisibilityType.followersOnly, primaryAccent, headingColor, isDark),
                ],
              ),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                  elevation: 0,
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
                    : Text(
                        'Depo Oluştur',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.black : AppColors.white,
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

  Widget _buildVisibilityOption(
    String label,
    VisibilityType value,
    Color primaryAccent,
    Color headingColor,
    bool isDark,
  ) {
    final isSelected = _visibility == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _visibility = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primaryAccent : AppColors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? (isDark ? AppColors.black : AppColors.white)
                    : headingColor.withOpacity(0.4),
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

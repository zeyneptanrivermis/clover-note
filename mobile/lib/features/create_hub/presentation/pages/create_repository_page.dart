import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:mobile/features/repository/domain/models/create_repository_request.dart';
import 'package:mobile/features/repository/presentation/providers/repository_provider.dart';
import 'package:mobile/shared/ui/widgets/hub_text_field.dart';
import 'package:mobile/shared/ui/widgets/hub_segmented_control.dart';
import 'package:mobile/shared/ui/widgets/hub_button.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

class CreateRepositoryPage extends ConsumerStatefulWidget {
  const CreateRepositoryPage({super.key});

  @override
  ConsumerState<CreateRepositoryPage> createState() => _CreateRepositoryPageState();
}

class _CreateRepositoryPageState extends ConsumerState<CreateRepositoryPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  late final PageController _colorPageController;
  
  VisibilityType _visibility = VisibilityType.public;
  int _selectedColorIndex = 0;
  final List<Color> _availableColors = [
    const Color(0xFF80CBC4), // Soft Mint
    const Color(0xFF9FA8DA), // Soft Indigo
    const Color(0xFFF48FB1), // Soft Pink
    const Color(0xFFFFCC80), // Soft Orange
    const Color(0xFF81D4FA), // Soft Blue
    const Color(0xFFA5D6A7), // Soft Green
    const Color(0xFFCE93D8), // Soft Purple
    const Color(0xFFBCAAA4), // Soft Brown
  ];

  @override
  void initState() {
    super.initState();
    _colorPageController = PageController(viewportFraction: 0.33, initialPage: 0);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _colorPageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      CloverAlert.show(
        context,
        title: 'Uyarı',
        message: 'Depo adı boş olamaz.',
        type: CloverAlertType.warning,
      );
      return;
    }

    final selectedColor = _availableColors[_selectedColorIndex];
    final result = await ref.read(repositoryProvider.notifier).createRepository(
          CreateRepositoryRequest(
            name: name,
            description: _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
            visibility: _visibility,
            color: '#${selectedColor.value.toRadixString(16).substring(2).toUpperCase()}',
          ),
        );

    if (!mounted) return;

    if (result != null) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLoading = ref.watch(repositoryProvider).isLoading;
    final selectedColor = _availableColors[_selectedColorIndex];
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFFBFBFB),
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(title: 'Yeni Depo'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const AppBarSpacer(),
            
            // Color Carousel - Limited Width
            Center(
              child: SizedBox(
                width: screenWidth * 0.6,
                height: 64,
                child: PageView.builder(
                  controller: _colorPageController,
                  onPageChanged: (index) {
                    setState(() => _selectedColorIndex = index);
                  },
                  itemCount: _availableColors.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedColorIndex == index;
                    final color = _availableColors[index];
                    
                    return Center(
                      child: GestureDetector(
                        onTap: () {
                          _colorPageController.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: isSelected ? 32 : 20,
                          height: isSelected ? 32 : 20,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            boxShadow: isSelected ? [
                              BoxShadow(
                                color: color.withOpacity(0.25),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              )
                            ] : null,
                            border: Border.all(
                              color: Colors.white,
                              width: isSelected ? 2 : 0,
                            ),
                          ),
                          child: isSelected 
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                            : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            // Short Line Divider
            Center(
              child: Container(
                width: 32,
                height: 3,
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Inputs
            HubTextField(
              controller: _nameController,
              label: 'Depo Adı',
              hint: 'Örn: Veri Yapıları 101',
              prefixIcon: Icons.folder_open_rounded,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              bottomSpacing: 32,
            ),

            HubTextField(
              controller: _descriptionController,
              label: 'Açıklama (Opsiyonel)',
              hint: 'Bu depo ne hakkında?',
              prefixIcon: Icons.description_outlined,
              maxLines: null,
              minLines: 3,
              bottomSpacing: 32,
            ),

            // Visibility Section
            HubSegmentedControl<VisibilityType>(
              label: 'GÖRÜNÜRLÜK',
              value: _visibility,
              items: [
                HubSegmentedItem(
                  value: VisibilityType.public, 
                  label: 'Halka Açık', 
                  icon: Icons.public_rounded
                ),
                HubSegmentedItem(
                  value: VisibilityType.shared, 
                  label: 'Paylaşılan', 
                  icon: Icons.people_rounded
                ),
                HubSegmentedItem(
                  value: VisibilityType.private, 
                  label: 'Özel', 
                  icon: Icons.lock_rounded
                ),
              ],
              onChanged: (val) => setState(() => _visibility = val),
              description: _getVisibilityDescription(_visibility),
            ),
            
            const SizedBox(height: 56),
            // CTA Button
            HubButton(
              text: 'Depoyu Oluştur',
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 48),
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

  String _getVisibilityLabel(VisibilityType type) {
    switch (type) {
      case VisibilityType.public: return 'Herkes';
      case VisibilityType.private: return 'Özel';
      case VisibilityType.followersOnly: return 'Takipçi';
      case VisibilityType.shared: return 'Ortak';
    }
  }

  String _getVisibilityDescription(VisibilityType type) {
    switch (type) {
      case VisibilityType.public: return 'Herkes tarafından bulunabilir ve görüntülenebilir.';
      case VisibilityType.private: return 'Sadece davet edilenler veya onaylananlar görebilir.';
      case VisibilityType.followersOnly: return 'Sadece sizi takip eden kullanıcılar erişebilir.';
      case VisibilityType.shared: return 'Belirli kullanıcılarla paylaşılan depo.';
    }
  }
}

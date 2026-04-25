import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../community/presentation/providers/community_provider.dart';
import 'application_success_page.dart';

class CreateCommunityPage extends ConsumerStatefulWidget {
  const CreateCommunityPage({super.key});

  @override
  ConsumerState<CreateCommunityPage> createState() => _CreateCommunityPageState();
}

class _CreateCommunityPageState extends ConsumerState<CreateCommunityPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _avatarUrlController = TextEditingController();
  final _bannerUrlController = TextEditingController();
  bool _isPublic = true;
  String _selectedCategory = 'Genel';
  bool _isCreating = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _avatarUrlController.dispose();
    _bannerUrlController.dispose();
    super.dispose();
  }

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(TextEditingController controller) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      // Gösterge amaçlı geçici bir metin
      setState(() {
        controller.text = "Yükleniyor...";
      });
      
      final url = await ref.read(communityProvider.notifier).uploadImage(image.path);
      if (url != null) {
        setState(() {
          controller.text = url;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Görsel başarıyla yüklendi ✅')),
        );
      } else {
        setState(() {
          controller.text = "";
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yükleme başarısız oldu ❌')),
        );
      }
    }
  }

  Future<void> _handleCreate() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen bir topluluk adı girin.')),
      );
      return;
    }

    setState(() => _isCreating = true);

    final success = await ref.read(communityProvider.notifier).createCommunity(
      name: _nameController.text,
      description: _descriptionController.text,
      category: _selectedCategory,
      visibility: _isPublic ? 1 : 2, // 1: Public, 2: Private
      avatarUrl: _avatarUrlController.text.isNotEmpty ? _avatarUrlController.text : null,
      bannerUrl: _bannerUrlController.text.isNotEmpty ? _bannerUrlController.text : null,
    );

    if (!mounted) return;
    setState(() => _isCreating = false);

    if (success != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ApplicationSuccessPage()),
      );
    } else {
      final error = ref.read(communityProvider).actionError;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Topluluk oluşturulurken bir hata oluştu.')),
      );
    }
  }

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
            const SizedBox(height: 32),
            Center(
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.brandPrimary.withOpacity(0.2), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandPrimary.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(Icons.groups_rounded, color: AppColors.brandPrimary, size: 40),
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
                'Bir topluluk başlatın ve akademik dünyayı birleştirin.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: headingColor.withOpacity(0.8),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('TOPLULUK ADI', headingColor),
                _buildTextField(
                  controller: _nameController,
                  hint: '',
                  headingColor: headingColor,
                  borderColor: borderColor,
                  isDark: isDark,
                ),
                const SizedBox(height: 24),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLabel('AÇIKLAMA', headingColor),
                    Text(
                      '${_descriptionController.text.length}/500',
                      style: TextStyle(color: subtleColor.withOpacity(0.6), fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                _buildTextField(
                  controller: _descriptionController,
                  hint: '',
                  maxLines: 4,
                  headingColor: headingColor,
                  borderColor: borderColor,
                  isDark: isDark,
                  onChanged: (val) => setState(() {}),
                ),
                const SizedBox(height: 24),

                _buildLabel('KATEGORİ', headingColor),
                _buildDropdown(
                  ['Genel', 'Mühendislik', 'Tıp', 'Sanat', 'Sosyal Bilimler'],
                  _selectedCategory,
                  (val) => setState(() => _selectedCategory = val!),
                  cardColor,
                  headingColor,
                  borderColor,
                  isDark,
                ),
                const SizedBox(height: 24),

                _buildLabel('GÖRSELLER', headingColor),
                _buildImageUploadArea(
                  label: 'Profil Fotoğrafı Seç (PP)',
                  controller: _avatarUrlController,
                  isDark: isDark,
                  borderColor: borderColor,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  primaryAccent: primaryAccent,
                  isCircle: true,
                ),
                const SizedBox(height: 16),
                _buildImageUploadArea(
                  label: 'Kapak Fotoğrafı Seç (Header)',
                  controller: _bannerUrlController,
                  isDark: isDark,
                  borderColor: borderColor,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  primaryAccent: primaryAccent,
                  isCircle: false,
                ),
                const SizedBox(height: 24),

                _buildToggleCard(cardColor, headingColor, primaryAccent, subtleColor, borderColor, isDark),
              ],
            ),
            const SizedBox(height: 32),
            Center(
              child: SizedBox(
                width: 220,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isCreating ? null : _handleCreate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                    shadowColor: AppColors.brandPrimary.withOpacity(0.3),
                  ),
                  child: _isCreating
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Topluluğu Oluştur',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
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
    required Color headingColor,
    required Color borderColor,
    required bool isDark,
    Function(String)? onChanged,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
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
        onChanged: onChanged,
        readOnly: readOnly,
        onTap: onTap,
        style: TextStyle(color: headingColor, fontSize: 15, fontWeight: FontWeight.w600),
        cursorColor: AppColors.brandPrimary,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: headingColor.withOpacity(0.4)),
          suffixIcon: suffixIcon,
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
          contentPadding: const EdgeInsets.all(18),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    List<String> items,
    String selected,
    Function(String?) onChanged,
    Color cardColor,
    Color headingColor,
    Color borderColor,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(canvasColor: cardColor),
        child: DropdownButtonFormField<String>(
          value: selected,
          dropdownColor: cardColor,
          borderRadius: BorderRadius.circular(20),
          icon: const Icon(Icons.expand_more_rounded, color: AppColors.brandPrimary, size: 24),
          style: TextStyle(color: headingColor, fontSize: 15, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          onChanged: onChanged,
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

  Widget _buildToggleCard(Color cardColor, Color headingColor, Color primaryAccent, Color subtleColor, Color borderColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brandPrimary.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Açık Topluluk',
                  style: TextStyle(color: headingColor, fontWeight: FontWeight.w800, fontSize: 14),
                ),
                Text(
                  'Herkes bulabilir ve katılabilir',
                  style: TextStyle(color: subtleColor.withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Switch(
            value: _isPublic,
            activeColor: AppColors.brandPrimary,
            onChanged: (val) => setState(() => _isPublic = val),
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadArea({
    required String label,
    required TextEditingController controller,
    required bool isDark,
    required Color borderColor,
    required Color headingColor,
    required Color subtleColor,
    required Color primaryAccent,
    bool isCircle = false,
  }) {
    final hasImage = controller.text.isNotEmpty && controller.text != "Yükleniyor...";
    final isUploading = controller.text == "Yükleniyor...";

    return InkWell(
      onTap: isUploading ? null : () => _pickImage(controller),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: isCircle ? 120 : 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.brandPrimary.withOpacity(0.4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (hasImage)
                Image.network(
                  controller.text,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Icon(Icons.error_outline, color: subtleColor),
                ),
              if (hasImage)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Icon(Icons.edit, color: Colors.white, size: 32),
                ),
              if (!hasImage)
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isUploading)
                      const CircularProgressIndicator(color: AppColors.brandPrimary)
                    else ...[
                      const Icon(Icons.cloud_upload_outlined, size: 40, color: AppColors.brandPrimary),
                      const SizedBox(height: 12),
                      Text(
                        label,
                        style: TextStyle(color: headingColor.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

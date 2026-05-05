import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../community/presentation/providers/community_provider.dart';
import 'application_success_page.dart';
import 'package:mobile/shared/ui/widgets/hub_text_field.dart';
import 'package:mobile/shared/ui/widgets/hub_button.dart';
import 'package:mobile/shared/ui/widgets/hub_select.dart';
import 'package:mobile/shared/ui/widgets/hub_segmented_control.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

import 'package:mobile/core/enums/visibility_type.dart';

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
  int _visibility = VisibilityType.public.value;
  int _selectedCategory = 1;
  bool _isCreating = false;

  static const Map<int, String> _categoryLabels = {
    1: 'Teknoloji', 2: 'Bilim', 3: 'Matematik', 4: 'Edebiyat', 5: 'Tarih',
    6: 'Sanat', 7: 'Ekonomi', 8: 'Hukuk', 9: 'Tıp', 10: 'Eğitim',
    11: 'Spor', 12: 'Müzik', 13: 'Sinema', 14: 'Oyun', 15: 'Dil',
    16: 'Felsefe', 17: 'Psikoloji', 18: 'Diğer',
  };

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
      setState(() => controller.text = "Yükleniyor...");
      final url = await ref.read(communityProvider.notifier).uploadImage(image.path);
      setState(() => controller.text = url ?? "");
    }
  }

  Future<void> _handleCreate() async {
    if (_nameController.text.isEmpty) {
      CloverAlert.show(
        context,
        title: 'Uyarı',
        message: 'Lütfen bir topluluk adı girin.',
        type: CloverAlertType.warning,
      );
      return;
    }

    setState(() => _isCreating = true);
    final success = await ref.read(communityProvider.notifier).createCommunity(
      name: _nameController.text,
      description: _descriptionController.text,
      category: _selectedCategory,
      visibility: _visibility,
      avatarUrl: _avatarUrlController.text.isNotEmpty ? _avatarUrlController.text : null,
      bannerUrl: _bannerUrlController.text.isNotEmpty ? _bannerUrlController.text : null,
    );

    if (!mounted) return;
    setState(() => _isCreating = false);

    if (success != null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ApplicationSuccessPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFFBFBFB),
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(title: 'Topluluk Oluştur'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const AppBarSpacer(),
            HubTextField(
              controller: _nameController,
              label: 'Topluluk Adı',
              hint: 'Topluluğunuzun adı nedir?',
              prefixIcon: Icons.title_rounded,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              bottomSpacing: 32,
            ),

            HubTextField(
              controller: _descriptionController,
              label: 'Açıklama',
              hint: 'Topluluk ne hakkında?',
              prefixIcon: Icons.description_outlined,
              maxLines: null,
              minLines: 4,
              bottomSpacing: 32,
            ),

            HubSelect<int>(
              label: 'Kategori',
              hint: 'Bir kategori seçin',
              value: _selectedCategory,
              items: _categoryLabels.entries.map((e) => HubSelectItem<int>(
                value: e.key,
                label: e.value,
                color: Colors.primaries[e.key % Colors.primaries.length],
              )).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
            const SizedBox(height: 32),

            _buildSectionTitle('Görseller'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildImageButton('Profil', _avatarUrlController, isDark)),
                const SizedBox(width: 12),
                Expanded(child: _buildImageButton('Kapak', _bannerUrlController, isDark)),
              ],
            ),
            const SizedBox(height: 32),

            _buildSectionTitle('Görünürlük'),
            const SizedBox(height: 12),
            HubSegmentedControl<int>(
              value: _visibility,
              items: [
                HubSegmentedItem(value: VisibilityType.public.value, label: 'Açık', icon: Icons.public_rounded),
                HubSegmentedItem(value: VisibilityType.private.value, label: 'Özel', icon: Icons.lock_rounded),
                HubSegmentedItem(value: VisibilityType.shared.value, label: 'Paylaşımlı', icon: Icons.group_rounded),
              ],
              onChanged: (v) => setState(() => _visibility = v),
              description: _visibilityDescription(),
            ),
            const SizedBox(height: 48),

            HubButton(
              text: 'Topluluğu Oluştur',
              isLoading: _isCreating,
              onPressed: _handleCreate,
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

  String _visibilityDescription() {
    switch (_visibility) {
      case 0: return 'Herkes topluluğu görebilir ve katılabilir.';
      case 1: return 'Sadece davet edilen veya onaylanan üyeler erişebilir.';
      case 2: return 'Belirli kişilerle paylaşılan, davet bağlantısıyla erişilir.';
      default: return '';
    }
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          title[0].toUpperCase() + title.substring(1).toLowerCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: AppColors.n400,
          ),
        ),
      ),
    );
  }


  Widget _buildImageButton(String label, TextEditingController controller, bool isDark) {
    final hasImg = controller.text.isNotEmpty && controller.text != "Yükleniyor...";
    return InkWell(
      onTap: () => _pickImage(controller),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.n0,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: hasImg ? AppColors.brandPrimary : AppColors.brandPrimary.withOpacity(0.2),
            width: 1.5,
          ),
          image: hasImg ? DecorationImage(image: NetworkImage(controller.text), fit: BoxFit.cover, opacity: 0.5) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          ],
        ),
      ),
    );
  }

}

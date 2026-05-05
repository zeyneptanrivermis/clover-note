import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/posts/domain/models/create_post_request.dart';
import 'package:mobile/features/posts/presentation/providers/post_provider.dart' show postProvider, communityPostsFamilyProvider;
import 'package:mobile/features/community/presentation/providers/community_provider.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/shared/ui/widgets/hub_text_field.dart';
import 'package:mobile/shared/ui/widgets/hub_button.dart';
import 'package:mobile/shared/ui/widgets/hub_select.dart';
import 'package:mobile/shared/ui/widgets/hub_segmented_control.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

class CreatePollPage extends ConsumerStatefulWidget {
  const CreatePollPage({super.key});

  @override
  ConsumerState<CreatePollPage> createState() => _CreatePollPageState();
}

class _CreatePollPageState extends ConsumerState<CreatePollPage> {
  final _titleController = TextEditingController();
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(text: 'Evet'),
    TextEditingController(text: 'Hayır'),
  ];
  bool _isMultipleChoice = false;
  bool _isLoading = false;
  bool _isCommunityTarget = false;
  String? _selectedCommunityId;
  int? _selectedDurationDays = 1; // Varsayılan 1 gün

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(communityProvider.notifier).fetchCommunities();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _questionController.dispose();
    for (final c in _optionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    if (_optionControllers.length <= 2) return;
    setState(() {
      _optionControllers[index].dispose();
      _optionControllers.removeAt(index);
    });
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final question = _questionController.text.trim();
    final options = _optionControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();

    if (title.isEmpty) {
      CloverAlert.show(
        context,
        title: 'Uyarı',
        message: 'Başlık boş olamaz.',
        type: CloverAlertType.warning,
      );
      return;
    }
    if (question.isEmpty) {
      CloverAlert.show(
        context,
        title: 'Uyarı',
        message: 'Soru boş olamaz.',
        type: CloverAlertType.warning,
      );
      return;
    }
    if (options.length < 2) {
      CloverAlert.show(
        context,
        title: 'Uyarı',
        message: 'En az 2 seçenek girilmeli.',
        type: CloverAlertType.warning,
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final post = await ref.read(postProvider.notifier).createPost(
            CreatePostRequest(
              title: title,
              communityId: _selectedCommunityId,
              postType: 2, // Poll
                poll: CreatePollRequest(
                  question: question,
                  isMultipleChoice: _isMultipleChoice,
                  endsAt: _selectedDurationDays != null 
                      ? DateTime.now().add(Duration(days: _selectedDurationDays!)) 
                      : null,
                  options: options,
                ),
            ),
          );
      if (!mounted) return;
      if (post != null) {
        if (_selectedCommunityId != null) {
          ref.invalidate(communityPostsFamilyProvider(_selectedCommunityId!));
        }
        CloverAlert.show(
          context,
          title: 'Başarılı',
          message: 'Anket oluşturuldu!',
          type: CloverAlertType.success,
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        CloverAlert.show(
          context,
          title: 'Hata',
          message: 'Anket oluşturulurken bir hata oluştu.',
          type: CloverAlertType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final communityState = ref.watch(communityProvider);
    final joinedCommunities = communityState.communities;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFFBFBFB),
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(title: 'Anket Başlat'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const AppBarSpacer(),
            HubSegmentedControl<bool>(
              label: 'Nerede paylaşılacak?',
              value: _isCommunityTarget,
              items: const [
                HubSegmentedItem(value: false, label: 'Profil'),
                HubSegmentedItem(value: true, label: 'Topluluk'),
              ],
              onChanged: (val) {
                setState(() {
                  _isCommunityTarget = val;
                  if (!val) _selectedCommunityId = null;
                });
              },
            ),
            
            if (_isCommunityTarget) ...[
              const SizedBox(height: 16),
              HubSelect<String?>(
                label: 'Hedef topluluk',
                hint: 'Paylaşılacak topluluğu seçin',
                value: _selectedCommunityId,
                items: joinedCommunities
                  .where((c) => c.userRole != null && c.userRole! >= 1)
                  .map((c) => HubSelectItem(
                    value: c.id as String?,
                    label: c.name as String,
                  )).toList(),
                onChanged: (val) => setState(() => _selectedCommunityId = val),
              ),
            ],
            const SizedBox(height: 32),

            HubTextField(
              controller: _titleController,
              label: 'Anket Başlığı',
              hint: 'Anket başlığını yazın...',
              prefixIcon: Icons.title_rounded,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              bottomSpacing: 32,
            ),

            HubTextField(
              controller: _questionController,
              label: 'Anket Sorusu',
              hint: 'Ne sormak istersiniz?',
              prefixIcon: Icons.help_outline_rounded,
              bottomSpacing: 32,
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('Seçenekler'),
                TextButton.icon(
                  onPressed: _addOption,
                  icon: const Icon(Icons.add_rounded, size: 18, color: AppColors.brandPrimary),
                  label: const Text('Seçenek Ekle', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.brandPrimary, fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ...List.generate(_optionControllers.length, (index) => _buildOptionField(index, isDark)),
            
            const SizedBox(height: 24),
            _buildToggle('Çoklu Seçim', 'Kullanıcılar birden fazla oy verebilir', _isMultipleChoice, (v) => setState(() => _isMultipleChoice = v), isDark),
            
            const SizedBox(height: 24),
            HubSelect<int?>(
              label: 'Anket Süresi',
              hint: 'Anket ne kadar açık kalsın?',
              value: _selectedDurationDays,
              items: const [
                HubSelectItem(value: 1, label: '1 Gün'),
                HubSelectItem(value: 3, label: '3 Gün'),
                HubSelectItem(value: 7, label: '1 Hafta'),
                HubSelectItem(value: 14, label: '2 Hafta'),
                HubSelectItem(value: 30, label: '1 Ay'),
                HubSelectItem(value: null, label: 'Süresiz (Kapatılana Kadar)'),
              ],
              onChanged: (val) => setState(() => _selectedDurationDays = val),
            ),
            
            const SizedBox(height: 48),
            HubButton(
              text: 'Anketi Başlat',
              isLoading: _isLoading,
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

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          title.toUpperCase(),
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

  Widget _buildOptionField(int index, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.n50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _optionControllers[index],
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  hintText: 'Seçenek ${index + 1}',
                  hintStyle: TextStyle(color: AppColors.n400.withOpacity(0.7), fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          if (_optionControllers.length > 2) ...[
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => _removeOption(index),
              icon: Icon(Icons.remove_circle_outline_rounded, color: Colors.red.withOpacity(0.7), size: 20),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildToggle(String title, String subtitle, bool value, Function(bool) onChanged, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.n50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: AppColors.n400)),
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged, activeColor: AppColors.brandPrimary),
        ],
      ),
    );
  }

}

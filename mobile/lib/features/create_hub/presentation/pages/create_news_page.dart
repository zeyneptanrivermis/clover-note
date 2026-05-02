import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/posts/domain/models/create_post_request.dart';
import 'package:mobile/features/posts/presentation/providers/post_provider.dart';
import 'package:mobile/features/community/presentation/providers/community_provider.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/shared/ui/widgets/hub_text_field.dart';
import 'package:mobile/shared/ui/widgets/hub_button.dart';
import 'package:mobile/shared/ui/widgets/hub_select.dart';
import 'package:mobile/shared/ui/widgets/hub_segmented_control.dart';

class CreateNewsPage extends ConsumerStatefulWidget {
  const CreateNewsPage({super.key});

  @override
  ConsumerState<CreateNewsPage> createState() => _CreateNewsPageState();
}

class _CreateNewsPageState extends ConsumerState<CreateNewsPage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isLoading = false;
  bool _isCommunityTarget = false;
  String? _selectedCommunityId;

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
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Başlık boş olamaz.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final post = await ref.read(postProvider.notifier).createPost(
            CreatePostRequest(
              title: title,
              content: _contentController.text.trim().isEmpty
                  ? null
                  : _contentController.text.trim(),
              communityId: _selectedCommunityId,
              postType: 1, // News
            ),
          );
      if (!mounted) return;
      if (post != null) {
        if (_selectedCommunityId != null) {
          ref.invalidate(communityPostsFamilyProvider(_selectedCommunityId!));
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Haber yayınlandı!'),
            backgroundColor: AppColors.brandPrimary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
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
      appBar: const CustomAppBar(title: 'Haber Yayınla'),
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
              label: 'Haber Başlığı',
              hint: 'Haber başlığını yazın...',
              prefixIcon: Icons.title_rounded,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              bottomSpacing: 32,
            ),

            HubTextField(
              controller: _contentController,
              label: 'Haber İçeriği',
              hint: 'Haber detaylarını buraya yazın...',
              prefixIcon: Icons.description_outlined,
              maxLines: null,
              minLines: 6,
              bottomSpacing: 48,
            ),

            HubButton(
              text: 'Haberi Yayınla',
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

}

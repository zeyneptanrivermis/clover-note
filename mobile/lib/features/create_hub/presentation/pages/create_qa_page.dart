import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/shared/ui/widgets/hub_text_field.dart';
import 'package:mobile/shared/ui/widgets/hub_button.dart';
import 'package:mobile/shared/ui/widgets/hub_select.dart';
import 'package:mobile/shared/ui/widgets/hub_segmented_control.dart';
import 'package:mobile/features/community/presentation/providers/community_provider.dart';

class CreateQAPage extends ConsumerStatefulWidget {
  const CreateQAPage({super.key});

  @override
  ConsumerState<CreateQAPage> createState() => _CreateQAPageState();
}

class _CreateQAPageState extends ConsumerState<CreateQAPage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFFBFBFB),
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(title: 'Soru Sor'),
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
                items: ref.watch(communityProvider).communities
                  .where((c) => c.userRole != null && c.userRole! >= 3)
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
              label: 'Sorunuz',
              hint: 'Neye yardıma ihtiyacınız var?',
              prefixIcon: Icons.help_outline_rounded,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              bottomSpacing: 32,
            ),

            HubTextField(
              controller: _contentController,
              label: 'Detaylı Açıklama (İsteğe bağlı)',
              hint: 'Daha iyi yanıtlar almak için daha fazla detay ekleyin...',
              prefixIcon: Icons.description_outlined,
              maxLines: null,
              minLines: 4,
              bottomSpacing: 32,
            ),

            // Tip Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.brandPrimary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.brandPrimary.withOpacity(0.12)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline_rounded, color: AppColors.brandPrimary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Net detaylar ve örnekler içeren sorular %50 daha fazla yanıt alır.',
                      style: TextStyle(
                        color: isDark ? Colors.white70 : AppColors.n600,
                        fontSize: 12,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),

            HubButton(
              text: 'Soruyu Gönder',
              onPressed: () {
                // Submit logic
              },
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

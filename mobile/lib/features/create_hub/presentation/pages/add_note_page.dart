import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/payment/domain/models/set_pricing_request.dart';
import 'package:mobile/features/payment/presentation/providers/payment_provider.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mobile/features/notes/presentation/controllers/note_controller.dart';
import 'package:mobile/features/repository/presentation/providers/repository_provider.dart';
import 'package:mobile/shared/ui/widgets/top_notification.dart';
import 'package:mobile/shared/ui/widgets/hub_text_field.dart';
import 'package:mobile/shared/ui/widgets/hub_segmented_control.dart';
import 'package:mobile/shared/ui/widgets/hub_button.dart';
import 'package:mobile/shared/ui/widgets/hub_select.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';

class AddNotePage extends ConsumerStatefulWidget {
  final String? selectedRepositoryName;
  final String? selectedRepositoryId;
  const AddNotePage({super.key, this.selectedRepositoryName, this.selectedRepositoryId});

  @override
  ConsumerState<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends ConsumerState<AddNotePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  VisibilityType _visibility = VisibilityType.public;
  
  late final NoteController _controller;
  String? _selectedRepositoryId;
  PlatformFile? _selectedFile;
  bool _isUploading = false;
  bool _isCommunityTarget = false;
  List<String> _tags = [];

  bool _enablePricing = false;
  final TextEditingController _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = NoteController(ref);
    _selectedRepositoryId = widget.selectedRepositoryId;
    _isCommunityTarget = _selectedRepositoryId != null;
    Future.microtask(() => ref.read(repositoryProvider.notifier).fetchRepositories());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final file = await _controller.pickNoteFile();
    if (file != null) setState(() => _selectedFile = file);
  }

  Future<void> _publishNote() async {
    if (_titleController.text.trim().isEmpty) {
      CloverAlert.show(
        context,
        title: 'Uyarı',
        message: 'Lütfen bir başlık giriniz.',
        type: CloverAlertType.warning,
      );
      return;
    }

    if (_selectedFile == null) {
      CloverAlert.show(
        context,
        title: 'Uyarı',
        message: 'Lütfen bir dosya seçiniz.',
        type: CloverAlertType.warning,
      );
      return;
    }

    setState(() => _isUploading = true);

    final noteId = await _controller.createNote(
      repositoryId: _selectedRepositoryId,
      title: _titleController.text,
      description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      file: _selectedFile!,
      tagIds: [],
      visibility: _visibility,
    );

    if (noteId != null && mounted) {
      // Stripe devre dışı (İleride aktif edilebilir)
      /*
      if (_enablePricing) {
        final priceValue = double.tryParse(_priceController.text.replaceAll(',', '.'));
        if (priceValue != null && priceValue > 0) {
          await ref.read(paymentProvider.notifier).setPricing(
            SetPricingRequest(
              resourceType: PaidResourceType.note,
              resourceId: noteId,
              unitAmount: (priceValue * 100).round(),
              currency: 'try',
            ),
          );
        }
      }
      */
      if (mounted) {
        CloverAlert.show(
          context,
          title: 'Başarılı',
          message: 'Not başarıyla yayınlandı',
          type: CloverAlertType.success,
        );
        Navigator.pop(context);
      }
    }
    if (mounted) setState(() => _isUploading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repoState = ref.watch(repositoryProvider);
    final user = ref.watch(authProvider).user;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFFBFBFB),
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(title: 'Not Yükle'),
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
                  if (!val) _selectedRepositoryId = null;
                });
              },
            ),
            
            if (_isCommunityTarget) ...[
              const SizedBox(height: 16),
              HubSelect<String?>(
                label: 'Hedef Topluluk',
                hint: 'Paylaşılacak topluluğu seçin',
                value: _selectedRepositoryId,
                items: repoState.repositories
                  .where((r) => r.ownerId == user?.appUserId)
                  .map((r) => HubSelectItem(
                    value: r.id as String?,
                    label: r.name as String,
                  )).toList(),
                onChanged: (val) => setState(() => _selectedRepositoryId = val),
              ),
            ],
            const SizedBox(height: 32),

            HubTextField(
              controller: _titleController,
              label: 'Not Başlığı',
              hint: 'Not başlığını yazın...',
              prefixIcon: Icons.title_rounded,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              bottomSpacing: 32,
            ),

            _buildSectionTitle('Dosya Seç'),
            const SizedBox(height: 12),
            _buildFilePicker(isDark),
            const SizedBox(height: 32),

            HubTextField(
              controller: _descriptionController,
              label: 'Açıklama / Önizleme',
              hint: 'Not içeriği hakkında kısa bilgi...',
              prefixIcon: Icons.description_outlined,
              maxLines: null,
              minLines: 4,
              bottomSpacing: 32,
            ),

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
                  value: VisibilityType.followersOnly, 
                  label: 'Takipçi', 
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
            const SizedBox(height: 32),

            // Stripe devre dışı (İleride aktif edilebilir)
            // _buildPricingSection(isDark),
            // const SizedBox(height: 48),

            HubButton(
              text: 'Notu Yayınla',
              isLoading: _isUploading,
              onPressed: _publishNote,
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


  Widget _buildFilePicker(bool isDark) {
    return InkWell(
      onTap: _pickFile,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.n50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _selectedFile != null ? AppColors.brandPrimary.withOpacity(0.3) : Colors.transparent,
            width: 1,
          ),
        ),
        child: Column(
          children: [
            if (_selectedFile == null) ...[
              const Icon(Icons.cloud_upload_outlined, color: AppColors.brandPrimary, size: 32),
              const SizedBox(height: 12),
              const Text('Dosya Seç (PDF, DOCX)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 4),
              Text('Maksimum 50MB', style: TextStyle(color: AppColors.n400, fontSize: 12)),
            ] else ...[
              Row(
                children: [
                  const Icon(Icons.insert_drive_file_rounded, color: AppColors.brandPrimary, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_selectedFile!.name, style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                        Text('${(_selectedFile!.size / 1024 / 1024).toStringAsFixed(2)} MB', style: TextStyle(color: AppColors.n400, fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => setState(() => _selectedFile = null), icon: const Icon(Icons.close_rounded, size: 20)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPricingSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.n50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _enablePricing ? AppColors.warningPrimary.withOpacity(0.3) : Colors.transparent,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.payments_rounded, color: _enablePricing ? AppColors.warningPrimary : AppColors.n400, size: 22),
              const SizedBox(width: 12),
              const Expanded(child: Text('Satışa Çıkar', style: TextStyle(fontWeight: FontWeight.w600))),
              Switch.adaptive(
                value: _enablePricing, 
                onChanged: (v) => setState(() => _enablePricing = v), 
                activeColor: AppColors.warningPrimary,
              ),
            ],
          ),
          if (_enablePricing) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                hintText: '0.00', 
                prefixText: '₺ ', 
                prefixStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.n400),
                border: InputBorder.none,
                hintStyle: TextStyle(color: AppColors.n300),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/payment/domain/models/set_pricing_request.dart';
import 'package:mobile/features/payment/presentation/providers/payment_provider.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'select_repository_page.dart';

import 'package:file_picker/file_picker.dart';
import 'package:mobile/features/notes/presentation/controllers/note_controller.dart';
import 'package:mobile/features/repository/presentation/providers/repository_provider.dart';
import 'package:mobile/shared/ui/widgets/top_notification.dart';
import 'package:mobile/shared/ui/widgets/visibility_selector.dart';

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
  List<String> _tags = ['fizik', 'elektromanyetizma'];

  bool _enablePricing = false;
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stripePriceIdCtrl = TextEditingController();
  final TextEditingController _stripeProductIdCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = NoteController(ref);
    _selectedRepositoryId = widget.selectedRepositoryId;
    Future.microtask(() => ref.read(repositoryProvider.notifier).fetchRepositories());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagController.dispose();
    _priceController.dispose();
    _stripePriceIdCtrl.dispose();
    _stripeProductIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final file = await _controller.pickNoteFile();
    if (file != null) {
      setState(() {
        _selectedFile = file;
      });
    }
  }

  Future<void> _publishNote() async {
    if (_titleController.text.trim().isEmpty) {
      TopNotification.show(
        context: context,
        title: 'Başlık Eksik',
        message: 'Lütfen notunuz için bir başlık giriniz.',
        onTap: () {},
      );
      return;
    }

    if (_selectedFile == null) {
      TopNotification.show(
        context: context,
        title: 'Dosya Eksik',
        message: 'Lütfen yüklenecek bir dosya seçiniz.',
        onTap: () {},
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

    setState(() => _isUploading = false);

    if (noteId != null && mounted) {
      if (_enablePricing) {
        final priceText = _priceController.text.trim();
        final priceValue = double.tryParse(priceText.replaceAll(',', '.'));
        if (priceValue != null && priceValue > 0) {
          await ref.read(paymentProvider.notifier).setPricing(
                SetPricingRequest(
                  resourceType: PaidResourceType.note,
                  resourceId: noteId,
                  unitAmount: (priceValue * 100).round(),
                  currency: 'try',
                  stripePriceId: _stripePriceIdCtrl.text.trim().isEmpty
                      ? null
                      : _stripePriceIdCtrl.text.trim(),
                  stripeProductId: _stripeProductIdCtrl.text.trim().isEmpty
                      ? null
                      : _stripeProductIdCtrl.text.trim(),
                ),
              );
        }
      }
        if (mounted) {
          TopNotification.show(
            context: context,
            title: 'Başarılı',
            message: 'Not başarıyla yayınlandı',
            onTap: () {},
          );
          if (Navigator.of(context).canPop()) {
            Navigator.popUntil(context, (route) => route.isFirst);
          }
        }
    } else if (mounted) {
      TopNotification.show(
        context: context,
        title: 'Hata',
        message: 'Not yayınlanırken bir hata oluştu',
        onTap: () {},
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
        padding: const EdgeInsets.all(20),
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
                child: const Icon(Icons.description_rounded, color: AppColors.brandPrimary, size: 40),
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
                'Yeni bir çalışma materyali yükle veya oluştur.',
                style: TextStyle(
                  color: headingColor.withOpacity(0.8),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            const SizedBox(height: 32),

            _buildLabel('HEDEF DEPO', headingColor),
            Consumer(
              builder: (context, ref, child) {
                final repoState = ref.watch(repositoryProvider);
                if (repoState.isLoading && repoState.repositories.isEmpty) {
                  return Container(
                    height: 56,
                    decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
                    child: const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                  );
                }
                
                final items = [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Row(
                      children: [
                        Icon(Icons.public_rounded, color: AppColors.brandPrimary, size: 20),
                        const SizedBox(width: 12),
                        Text('Depodan Bağımsız Paylaş', style: TextStyle(color: headingColor, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  ...repoState.repositories.map((repo) {
                    return DropdownMenuItem<String?>(
                      value: repo.id,
                      child: Row(
                        children: [
                          Icon(Icons.folder_rounded, color: AppColors.brandPrimary.withOpacity(0.7), size: 20),
                          const SizedBox(width: 12),
                          Text(repo.name, style: TextStyle(color: headingColor, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    );
                  }),
                ];

                final isValid = items.any((item) => item.value == _selectedRepositoryId);
                if (!isValid) _selectedRepositoryId = null;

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
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      canvasColor: cardColor,
                    ),
                    child: DropdownButtonFormField<String?>(
                      value: _selectedRepositoryId,
                      dropdownColor: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      icon: const Icon(Icons.expand_more_rounded, color: AppColors.brandPrimary, size: 24),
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
                      items: items,
                      onChanged: (val) {
                        FocusScope.of(context).unfocus();
                        setState(() => _selectedRepositoryId = val);
                      },
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            _buildLabel('NOT BAŞLIĞI', headingColor),
            _buildTextField(
              controller: _titleController,
              hint: '',
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
              isDark: isDark,
            ),
            const SizedBox(height: 24),

             _buildLabel('DOSYA YÜKLE', headingColor),
            InkWell(
              onTap: _pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedFile != null ? AppColors.brandPrimary : AppColors.brandPrimary.withOpacity(0.4),
                    width: _selectedFile != null ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    if (_selectedFile == null) ...[
                      const Icon(Icons.cloud_upload_outlined, color: AppColors.brandPrimary, size: 40),
                      const SizedBox(height: 12),
                      Text('PDF veya Doküman Seç', style: TextStyle(color: headingColor.withOpacity(0.7), fontWeight: FontWeight.w800, fontSize: 13)),
                    ] else ...[
                      Row(
                        children: [
                          const Icon(Icons.picture_as_pdf_rounded, color: AppColors.brandPrimary, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _selectedFile!.name,
                                      style: TextStyle(color: headingColor, fontSize: 13, fontWeight: FontWeight.bold),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (_isUploading)
                                      Text('%75', style: TextStyle(color: subtleColor, fontSize: 11)),
                                  ],
                                ),
                                if (_isUploading) ...[
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: 0.75,
                                      backgroundColor: headingColor.withOpacity(0.05),
                                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
                                      minHeight: 6,
                                    ),
                                  ),
                                ] else ...[
                                  const SizedBox(height: 4),
                                  Text('Dosya seçildi', style: TextStyle(color: AppColors.brandPrimary, fontSize: 11, fontWeight: FontWeight.w700)),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            icon: Icon(Icons.close, color: subtleColor.withOpacity(0.5), size: 20),
                            onPressed: () => setState(() => _selectedFile = null),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            _buildLabel('ÖNİZLEME / İÇİNDEKİLER', headingColor),
            _buildTextField(
              controller: _descriptionController,
              hint: '',
              maxLines: 5,
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
              isDark: isDark,
            ),
            const SizedBox(height: 32),

            // Tags Section
            _buildLabel('ETİKETLER', headingColor),
            Wrap(
              spacing: 8,
              children: [
                ..._tags.map((tag) => _buildTag(tag, primaryAccent)),
                ActionChip(
                  label: const Text('+', style: TextStyle(color: AppColors.brandPrimary, fontWeight: FontWeight.w900)),
                  onPressed: () {
                    if (_tagController.text.isNotEmpty) {
                      setState(() {
                         _tags.add(_tagController.text);
                         _tagController.clear();
                      });
                    }
                  },
                  backgroundColor: AppColors.brandPrimary.withOpacity(0.05),
                  side: BorderSide(color: AppColors.brandPrimary.withOpacity(0.1)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ],
            ),
            const SizedBox(height: 32),

            _buildLabel('GÖRÜNÜRLÜK', headingColor),
            VisibilitySelector(
              currentVisibility: _visibility,
              activeColor: primaryAccent,
              onVisibilityChanged: (val) {
                setState(() => _visibility = val);
                if (_enablePricing && val != VisibilityType.public) {
                  setState(() => _enablePricing = false);
                }
              },
            ),
            if (_enablePricing)
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 6),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, size: 13, color: AppColors.warningPrimary),
                    const SizedBox(width: 4),
                    Text(
                      'Ücretli içerik herkese görünür, dosyaya erişim ödeme gerektirir',
                      style: TextStyle(fontSize: 11, color: AppColors.warningPrimary),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Pricing Section
            _buildPricingSection(isDark, cardColor, headingColor, subtleColor, borderColor, primaryAccent),
            const SizedBox(height: 40),

            // Submit Button
            Center(
              child: SizedBox(
                width: 220,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isUploading ? null : _publishNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                    shadowColor: AppColors.brandPrimary.withOpacity(0.3),
                  ),
                  child: _isUploading 
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Notu Yayınla',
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

  Widget _buildPricingSection(
    bool isDark,
    Color cardColor,
    Color headingColor,
    Color subtleColor,
    Color borderColor,
    Color primaryAccent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _enablePricing
              ? AppColors.warningPrimary.withOpacity(0.5)
              : borderColor.withOpacity(0.3),
          width: _enablePricing ? 2 : 1,
        ),
        boxShadow: [
          if (_enablePricing)
            BoxShadow(
              color: AppColors.warningPrimary.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => setState(() {
              _enablePricing = !_enablePricing;
              if (_enablePricing) _visibility = VisibilityType.public;
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _enablePricing ? AppColors.warningPrimary : AppColors.warningPrimary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.payments_rounded,
                      size: 22,
                      color: _enablePricing ? Colors.white : AppColors.warningPrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Satışa Çıkar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: headingColor,
                          ),
                        ),
                        Text(
                          'Bu not için bir fiyat belirleyin',
                          style: TextStyle(
                            fontSize: 13,
                            color: subtleColor.withOpacity(0.7),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _enablePricing,
                    onChanged: (v) => setState(() {
                      _enablePricing = v;
                      if (v) _visibility = VisibilityType.public;
                    }),
                    activeColor: AppColors.warningPrimary,
                  ),
                ],
              ),
            ),
          ),
          if (_enablePricing) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: isDark ? Colors.black.withOpacity(0.2) : AppColors.n50.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    'SATIŞ FİYATI',
                    style: TextStyle(
                      color: AppColors.warningPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicWidth(
                    child: TextField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: headingColor,
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                      cursorColor: AppColors.warningPrimary,
                      decoration: InputDecoration(
                        hintText: '0.00',
                        hintStyle: TextStyle(color: headingColor.withOpacity(0.1)),
                        prefixText: '₺',
                        prefixStyle: TextStyle(
                          color: AppColors.warningPrimary.withOpacity(0.5),
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: ExpansionTile(
                title: Text(
                  'Gelişmiş Ödeme Ayarları',
                  style: TextStyle(
                    color: subtleColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                iconColor: subtleColor,
                collapsedIconColor: subtleColor,
                children: [
                  const SizedBox(height: 12),
                  _buildLabel('STRIPE PRICE ID', headingColor),
                  _buildTextField(
                    controller: _stripePriceIdCtrl,
                    hint: 'price_...',
                    cardColor: isDark ? AppColors.n900 : AppColors.n50,
                    headingColor: headingColor,
                    borderColor: borderColor,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('STRIPE PRODUCT ID', headingColor),
                  _buildTextField(
                    controller: _stripeProductIdCtrl,
                    hint: 'prod_...',
                    cardColor: isDark ? AppColors.n900 : AppColors.n50,
                    headingColor: headingColor,
                    borderColor: borderColor,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ],
        ],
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


  Widget _buildTag(String label, Color primary) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Chip(
        label: Text('#$label', style: TextStyle(color: AppColors.brandPrimary, fontSize: 12, fontWeight: FontWeight.w800)),
        backgroundColor: AppColors.brandPrimary.withOpacity(0.1),
        side: BorderSide(color: AppColors.brandPrimary.withOpacity(0.1)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        deleteIcon: const Icon(Icons.close, size: 14, color: AppColors.brandPrimary),
        onDeleted: () {
          setState(() {
            _tags.remove(label);
          });
        },
      ),
    );
  }
}










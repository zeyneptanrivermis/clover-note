import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'select_repository_page.dart';

import 'package:file_picker/file_picker.dart';
import 'package:mobile/features/notes/presentation/controllers/note_controller.dart';
import 'package:mobile/features/repository/presentation/providers/repository_provider.dart';
import 'package:mobile/shared/ui/widgets/top_notification.dart';

class AddNotePage extends ConsumerStatefulWidget {
  final String? selectedRepositoryName;
  final String? selectedRepositoryId;
  const AddNotePage({super.key, this.selectedRepositoryName, this.selectedRepositoryId});

  @override
  ConsumerState<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends ConsumerState<AddNotePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  VisibilityType _visibility = VisibilityType.public;
  
  late final NoteController _controller;
  String? _selectedRepositoryId;
  PlatformFile? _selectedFile;
  bool _isUploading = false;
  List<String> _tags = ['fizik', 'elektromanyetizma'];

  @override
  void initState() {
    super.initState();
    _controller = NoteController(ref);
    _selectedRepositoryId = widget.selectedRepositoryId;
    Future.microtask(() => ref.read(repositoryProvider.notifier).fetchRepositories());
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

    final success = await _controller.createNote(
      repositoryId: _selectedRepositoryId,
      title: _titleController.text,
      file: _selectedFile!,
      tagIds: [], // Current implementation uses List<Guid> as string for now
      visibility: _visibility,
    );

    setState(() => _isUploading = false);

    if (success && mounted) {
      TopNotification.show(
        context: context,
        title: 'Başarılı',
        message: 'Not başarıyla yayınlandı',
        onTap: () {},
      );
      Navigator.popUntil(context, (route) => route.isFirst);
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
                    'Not Ekle',
                    style: TextStyle(
                      color: headingColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Yeni bir çalışma materyali yükle veya oluştur',
                    style: TextStyle(
                      color: subtleColor,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            _buildLabel('Hedef Depo', subtleColor),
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
                    child: Text('Depodan Bağımsız Paylaş', style: TextStyle(color: headingColor, fontWeight: FontWeight.bold)),
                  ),
                  ...repoState.repositories.map((repo) {
                    return DropdownMenuItem<String?>(
                      value: repo.id,
                      child: Text(repo.name, style: TextStyle(color: headingColor)),
                    );
                  }),
                ];

                final isValid = items.any((item) => item.value == _selectedRepositoryId);
                if (!isValid) _selectedRepositoryId = null;

                return DropdownButtonFormField<String?>(
                  value: _selectedRepositoryId,
                  dropdownColor: cardColor,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  icon: Icon(Icons.folder_open_rounded, color: subtleColor),
                  items: items,
                  onChanged: (val) {
                    FocusScope.of(context).unfocus();
                    setState(() => _selectedRepositoryId = val);
                  },
                );
              },
            ),
            const SizedBox(height: 24),

            _buildLabel('Not Başlığı *', subtleColor),
            _buildTextField(
              controller: _titleController,
              hint: 'Örn: Maxwell Denklemleri İncelemesi',
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
            ),
            const SizedBox(height: 24),

             _buildLabel('Dosya Yükle', subtleColor),
            InkWell(
              onTap: _pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: _selectedFile != null ? Colors.teal : headingColor.withOpacity(0.05),
                    width: _selectedFile != null ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    if (_selectedFile == null) ...[
                      const Icon(Icons.cloud_upload_outlined, color: Colors.teal, size: 40),
                      const SizedBox(height: 12),
                      Text('PDF veya Doküman Seç', style: TextStyle(color: subtleColor, fontWeight: FontWeight.bold)),
                    ] else ...[
                      Row(
                        children: [
                          const Icon(Icons.picture_as_pdf_rounded, color: Colors.teal, size: 32),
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
                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.teal),
                                      minHeight: 6,
                                    ),
                                  ),
                                ] else ...[
                                  const SizedBox(height: 4),
                                  Text('Dosya seçildi', style: TextStyle(color: Colors.teal, fontSize: 11)),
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

            _buildLabel('Not Yaz (Opsiyonel)', subtleColor),
            _buildTextField(
              controller: _tagController,
              hint: 'İçerik hakkında kısa bilgi veya ek notlar...',
              maxLines: 4,
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
            ),
            const SizedBox(height: 32),

            // Tags Section
            _buildLabel('Etiketler', subtleColor),
            Wrap(
              spacing: 8,
              children: [
                ..._tags.map((tag) => _buildTag(tag, primaryAccent)),
                ActionChip(
                  label: const Text('+', style: TextStyle(color: Colors.teal)),
                  onPressed: () {
                    // Simple logic to add tag from tagController if needed
                    if (_tagController.text.isNotEmpty) {
                      setState(() {
                         _tags.add(_tagController.text);
                         _tagController.clear();
                      });
                    }
                  },
                  backgroundColor: Colors.teal.withOpacity(0.1),
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Visibility Section
            DropdownButtonFormField<VisibilityType>(
              value: _visibility,
              dropdownColor: cardColor,
              decoration: InputDecoration(
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
              items: [VisibilityType.public, VisibilityType.private, VisibilityType.followersOnly].map((VisibilityType value) {
                return DropdownMenuItem<VisibilityType>(
                  value: value,
                  child: Text(value.toDisplayString(), style: TextStyle(color: headingColor)),
                );
              }).toList(),
              onChanged: (val) => setState(() => _visibility = val!),
            ),
            const SizedBox(height: 40),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _publishNote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  elevation: 0,
                ),
                child: _isUploading 
                  ? const CircularProgressIndicator(color: AppColors.white)
                  : Text(
                      'Notu Yayınla',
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

  Widget _buildTag(String label, Color primary) {
    return Chip(
      label: Text('#$label', style: TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.bold)),
      backgroundColor: primary.withOpacity(0.1),
      side: BorderSide.none,
      deleteIcon: Icon(Icons.close, size: 14, color: primary),
      onDeleted: () {
        setState(() {
          _tags.remove(label);
        });
      },
    );
  }
}










import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import 'package:mobile/features/notes/domain/models/update_note_request.dart';
import 'package:mobile/features/notes/presentation/controllers/note_controller.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/shared/ui/widgets/top_notification.dart';
import 'package:file_picker/file_picker.dart';

class EditNotePage extends ConsumerStatefulWidget {
  final NoteListItem note;
  const EditNotePage({super.key, required this.note});

  @override
  ConsumerState<EditNotePage> createState() => _EditNotePageState();
}

class _EditNotePageState extends ConsumerState<EditNotePage> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late VisibilityType _visibility;
  late final NoteController _controller;
  PlatformFile? _selectedFile;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _controller = NoteController(ref);
    _titleController = TextEditingController(text: widget.note.title);
    _descriptionController = TextEditingController(text: widget.note.description);
    _visibility = widget.note.visibility;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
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

  Future<void> _updateNote() async {
    if (_titleController.text.trim().isEmpty) {
      TopNotification.show(
        context: context,
        title: 'Başlık Eksik',
        message: 'Lütfen notunuz için bir başlık giriniz.',
        onTap: () {},
      );
      return;
    }

    setState(() => _isUpdating = true);
    try {
      final request = UpdateNoteRequest(
        title: _titleController.text,
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        visibility: _visibility,
        file: _selectedFile,
      );

      final success = await _controller.updateNote(widget.note.id, request);

      if (success && mounted) {
        TopNotification.show(
          context: context,
          title: 'Başarılı',
          message: 'Not başarıyla güncellendi',
          onTap: () {},
        );
        Navigator.pop(context, true);
      } else if (mounted) {
        TopNotification.show(
          context: context,
          title: 'Hata',
          message: 'Not güncellenirken bir hata oluştu',
          onTap: () {},
        );
      }
    } catch (e) {
      debugPrint('Update note error: $e');
      if (mounted) {
        TopNotification.show(
          context: context,
          title: 'Hata',
          message: 'Not güncellenirken bir istisna oluştu',
          onTap: () {},
        );
      }
    } finally {
      setState(() => _isUpdating = false);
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
      appBar: CustomAppBar(
        title: 'Notu Düzenle',
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryAccent),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Not Başlığı', subtleColor),
            _buildTextField(
              controller: _titleController,
              hint: 'Not Başlığı',
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
            ),
            const SizedBox(height: 24),

            _buildLabel('Önizleme / İçindekiler', subtleColor),
            _buildTextField(
              controller: _descriptionController,
              hint: 'Açıklama...',
              maxLines: 5,
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
            ),
            const SizedBox(height: 24),

            _buildLabel('Dosyayı Güncelle (Opsiyonel)', subtleColor),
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
                      Text('Yeni Dosya Seç (Değiştirmek için)', style: TextStyle(color: subtleColor, fontWeight: FontWeight.bold)),
                    ] else ...[
                      Row(
                        children: [
                          const Icon(Icons.picture_as_pdf_rounded, color: Colors.teal, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _selectedFile!.name,
                              style: TextStyle(color: headingColor, fontSize: 13, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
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

            _buildLabel('Görünürlük', subtleColor),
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

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isUpdating ? null : () async {
                  debugPrint('Güncellemeleri Kaydet button pressed');
                  await _updateNote();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                child: _isUpdating 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Güncellemeleri Kaydet',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
              ),
            ),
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
        style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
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
}

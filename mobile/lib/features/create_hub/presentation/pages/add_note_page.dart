import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'select_repository_page.dart';

import 'dart:io';
import 'package:mobile/features/notes/presentation/controllers/note_controller.dart';

class AddNotePage extends StatefulWidget {
  final String? selectedRepositoryName;
  final String? selectedRepositoryId;
  const AddNotePage({super.key, this.selectedRepositoryName, this.selectedRepositoryId});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  String _visibility = 'AÃ§Ä±k';
  
  final NoteController _controller = NoteController();
  File? _selectedFile;
  bool _isUploading = false;
  List<String> _tags = ['fizik', 'elektromanyetizma'];

  Future<void> _pickFile() async {
    final file = await _controller.pickNoteFile();
    if (file != null) {
      setState(() {
        _selectedFile = file;
      });
    }
  }

  Future<void> _publishNote() async {
    if (_selectedFile == null || _titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('LÃ¼tfen baÅŸlÄ±k ve dosya seÃ§iniz')),
      );
      return;
    }

    setState(() => _isUploading = true);

    final success = await _controller.createNote(
      repositoryId: widget.selectedRepositoryId,
      title: _titleController.text,
      file: _selectedFile!,
      tagIds: [], // Current implementation uses List<Guid> as string for now
      visibility: _visibility == 'AÃ§Ä±k' ? 1 : (_visibility == 'Gizli' ? 2 : 3),
    );

    setState(() => _isUploading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not baÅŸarÄ±yla yayÄ±nlandÄ±')),
      );
      Navigator.popUntil(context, (route) => route.isFirst);
    } else if (mounted) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not yayÄ±nlanÄ±rken bir hata oluÅŸtu')),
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
                    'Yeni bir Ã§alÄ±ÅŸma materyali yÃ¼kle veya oluÅŸtur',
                    style: TextStyle(
                      color: subtleColor,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Repository Context Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.teal.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.folder_rounded, color: Colors.teal, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YÃœKLENEN DEPO',
                          style: TextStyle(
                            color: subtleColor.withOpacity(0.5),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          widget.selectedRepositoryName ?? 'Depo seÃ§ilmedi',
                          style: TextStyle(
                            color: headingColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('DeÄŸiÅŸtir', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildLabel('Not BaÅŸlÄ±ÄŸÄ± *', subtleColor),
            _buildTextField(
              controller: _titleController,
              hint: 'Ã–rn: Maxwell Denklemleri Ä°ncelemesi',
              cardColor: cardColor,
              headingColor: headingColor,
              borderColor: borderColor,
            ),
            const SizedBox(height: 24),

             _buildLabel('Dosya YÃ¼kle', subtleColor),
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
                      Text('PDF veya DokÃ¼man SeÃ§', style: TextStyle(color: subtleColor, fontWeight: FontWeight.bold)),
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
                                      _selectedFile!.path.split('/').last,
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
                                  Text('Dosya seÃ§ildi', style: TextStyle(color: Colors.teal, fontSize: 11)),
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
              hint: 'Ä°Ã§erik hakkÄ±nda kÄ±sa bilgi veya ek notlar...',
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
            _buildLabel('GÃ¶rÃ¼nÃ¼rlÃ¼k', subtleColor),
            DropdownButtonFormField<String>(
              value: _visibility,
              dropdownColor: cardColor,
              decoration: InputDecoration(
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
              items: ['AÃ§Ä±k', 'Gizli', 'PaylaÅŸÄ±lan'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value, style: TextStyle(color: headingColor)),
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
                      'Notu YayÄ±nla',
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










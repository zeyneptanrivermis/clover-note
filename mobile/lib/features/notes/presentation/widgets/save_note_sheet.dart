import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../providers/bookmark_provider.dart';
import '../providers/collection_provider.dart';

class SaveNoteSheet extends ConsumerStatefulWidget {
  final String noteId;
  final String noteTitle;

  const SaveNoteSheet({
    super.key,
    required this.noteId,
    required this.noteTitle,
  });

  @override
  ConsumerState<SaveNoteSheet> createState() => _SaveNoteSheetState();
}

class _SaveNoteSheetState extends ConsumerState<SaveNoteSheet> {
  String? selectedCollectionId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(collectionProvider.notifier).fetchMyCollections();
      ref.read(bookmarkProvider.notifier).checkBookmarkStatus(widget.noteId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBookmarked = ref.watch(bookmarkProvider.select((s) => s.bookmarkStatus[widget.noteId] ?? false));
    final collectionsState = ref.watch(collectionProvider);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 8, bottom: 20),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_add_rounded,
                  color: AppColors.lightPrimary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBookmarked ? 'Kaydı Güncelle' : 'Notu Kaydet',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      isBookmarked ? 'Koleksiyonu değiştirebilir veya kaldırabilirsin.' : 'Kütüphanene ekle ve organize et.',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Collections Section
          const Text(
            'KOLEKSİYON SEÇ (OPSİYONEL)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: AppColors.lightSubtle,
            ),
          ),
          const SizedBox(height: 12),
          
          if (collectionsState.isLoading)
            const Center(child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(),
            ))
          else if (collectionsState.collections.isEmpty)
             _buildEmptyCollections(isDark)
          else
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: collectionsState.collections.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildAddCollectionButton(isDark);
                  }
                  final col = collectionsState.collections[index - 1];
                  final isSelected = selectedCollectionId == col.id;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCollectionId = isSelected ? null : col.id;
                      });
                    },
                    child: Container(
                      width: 80,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? AppColors.lightPrimary.withOpacity(0.1)
                            : (isDark ? AppColors.darkSurface : AppColors.lightBackground),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected 
                              ? AppColors.lightPrimary 
                              : (isDark ? Colors.white10 : Colors.black12),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isSelected ? Icons.folder_rounded : Icons.folder_open_rounded,
                            color: isSelected ? AppColors.lightPrimary : (isDark ? Colors.white70 : AppColors.lightSubtle),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              col.name,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? AppColors.lightPrimary : (isDark ? Colors.white70 : AppColors.lightHeading),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 32),

          // Main Action Buttons
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    // 1. Toggle bookmark if not already bookmarked
                    if (!isBookmarked) {
                      await ref.read(bookmarkProvider.notifier).toggleBookmark(widget.noteId);
                    }

                    // 2. Add to collection if selected
                    if (selectedCollectionId != null) {
                      await ref.read(collectionProvider.notifier).addNoteToCollection(selectedCollectionId!, widget.noteId);
                    }

                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(selectedCollectionId != null 
                            ? 'Başarıyla güncellendi!' 
                            : 'Not kaydedilenlere eklendi!'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.lightPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lightPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isBookmarked ? 'Değişiklikleri Kaydet' : 'Kaydet',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              
              if (isBookmarked) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: () async {
                      await ref.read(bookmarkProvider.notifier).toggleBookmark(widget.noteId);
                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Kaydedilenlerden kaldırıldı'),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: Colors.redAccent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.red.withOpacity(0.5)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      foregroundColor: Colors.redAccent,
                    ),
                    child: const Text(
                      'Kaydedilenlerden Kaldır',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddCollectionButton(bool isDark) {
    return GestureDetector(
      onTap: _showCreateCollectionDialog,
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.lightBorder.withOpacity(0.5),
            style: BorderStyle.none,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, color: AppColors.lightPrimary),
            const SizedBox(height: 8),
            const Text(
              'Yeni',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCollections(bool isDark) {
    return GestureDetector(
      onTap: _showCreateCollectionDialog,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.lightBorder.withOpacity(0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.create_new_folder_outlined, color: AppColors.lightPrimary),
            const SizedBox(width: 12),
            const Text(
              'İlk koleksiyonunu oluştur',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateCollectionDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yeni Koleksiyon'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Koleksiyon Adı'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await ref.read(collectionProvider.notifier).createCollection(controller.text);
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Oluştur'),
          ),
        ],
      ),
    );
  }
}

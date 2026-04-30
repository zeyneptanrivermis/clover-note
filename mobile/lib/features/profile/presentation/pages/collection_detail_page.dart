import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../notes/presentation/providers/collection_provider.dart';

class CollectionDetailPage extends ConsumerStatefulWidget {
  final String collectionId;
  final String title;

  const CollectionDetailPage({
    super.key,
    required this.collectionId,
    required this.title,
  });

  @override
  ConsumerState<CollectionDetailPage> createState() => _CollectionDetailPageState();
}

class _CollectionDetailPageState extends ConsumerState<CollectionDetailPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(collectionProvider.notifier).fetchCollectionNotes(widget.collectionId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final notes = ref.watch(collectionProvider).collectionNotes[widget.collectionId] ?? [];

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.transparent,
        elevation: 0,
        foregroundColor: isDark
            ? AppColors.darkHeading
            : AppColors.lightHeading,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: notes.isEmpty 
          ? const Center(child: Text('No notes in this collection'))
          : GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return _buildSavedNoteCard(
                  context,
                  isDark: isDark,
                  title: note.title,
                  stats: 'Note',
                  imageUrl: note.fileUrl,
                );
              },
            ),
      ),
    );
  }

  Widget _buildSavedNoteCard(
    BuildContext context, {
    required bool isDark,
    required String title,
    required String stats,
    required String imageUrl,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(18),
                    image: imageUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(imageUrl),
                            fit: BoxFit.cover,
                            opacity: 0.6,
                          )
                        : null,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.description_rounded,
                      color: AppColors.lightPrimary.withOpacity(
                        imageUrl.isNotEmpty ? 0.4 : 0.3,
                      ),
                      size: 40,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'PDF',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: AppColors.lightHeading,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.white : AppColors.lightHeading,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            stats,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.lightSubtle,
            ),
          ),
        ],
      ),
    );
  }
}










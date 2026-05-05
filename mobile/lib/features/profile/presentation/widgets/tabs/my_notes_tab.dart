import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/notes/presentation/providers/note_provider.dart';
import 'package:mobile/shared/ui/domain/note/compact_note_card.dart';

class MyNotesTab extends ConsumerStatefulWidget {
  final bool isDark;

  const MyNotesTab({super.key, required this.isDark});

  @override
  ConsumerState<MyNotesTab> createState() => _MyNotesTabState();
}

class _MyNotesTabState extends ConsumerState<MyNotesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Sayfa açıldığında GET isteği atarak notları çekiyoruz.
    Future.microtask(() {
      ref.read(noteProvider.notifier).fetchNotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = widget.isDark;
    final noteState = ref.watch(noteProvider);
    
    return RefreshIndicator(
      onRefresh: () => ref.read(noteProvider.notifier).fetchNotes(),
      color: AppColors.brandPrimary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader('Notlarım', () {
              // Not ekleme sayfasına yönlendirme eklenebilir.
            }),
            const SizedBox(height: 12),
            
            if (noteState.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: CircularProgressIndicator(color: AppColors.brandPrimary),
                ),
              )
            else if (noteState.errorMessage != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    'Hata: ${noteState.errorMessage}',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              )
            else if (noteState.notes.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    'Henüz bağımsız bir notunuz bulunmuyor.',
                    style: TextStyle(color: AppColors.lightSubtle),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: noteState.notes.length,
                itemBuilder: (context, index) {
                  final note = noteState.notes[index];
                  return CompactNoteCard(
                    noteId: note.id,
                    title: note.title ?? 'Adsız Not',
                    subtitle: 'Tarih: ${note.createdAt.day}/${note.createdAt.month}/${note.createdAt.year}',
                    likes: note.likeCount.toString(),
                    downloads: note.viewCount.toString(),
                    hasImage: false,
                  );
                },
              ),
              
            const SizedBox(height: 120), // Alttan boşluk - Nav bar çakışmasını önler
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String title, VoidCallback onAdd) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: widget.isDark ? AppColors.white : AppColors.lightHeading,
          ),
        ),
      ],
    );
  }
}

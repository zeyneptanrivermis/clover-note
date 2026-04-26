import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import 'package:mobile/features/notes/data/repositories/note_repository_impl.dart';
import 'package:mobile/features/notes/presentation/pages/note_detail_page.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';

class LikedTab extends StatefulWidget {
  final bool isDark;

  const LikedTab({super.key, required this.isDark});

  @override
  State<LikedTab> createState() => _LikedTabState();
}

class _LikedTabState extends State<LikedTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final NoteRepositoryImpl _repo = NoteRepositoryImpl();
  List<NoteListItem> _notes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final notes = await _repo.getLikedNotes();
      final validNotes = notes.where((n) =>
        n.id.isNotEmpty &&
        n.id != '00000000-0000-0000-0000-000000000000' &&
        n.title != null &&
        n.title!.isNotEmpty
      ).toList();
      if (mounted) setState(() { _notes = validNotes; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'Beğenilen notlar yüklenemedi.'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = widget.isDark;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary));
    }

    if (_error != null) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.lightSubtle),
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: AppColors.lightSubtle)),
          const SizedBox(height: 16),
          TextButton(onPressed: _load, child: const Text('Tekrar Dene')),
        ]),
      );
    }

    if (_notes.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.favorite_outline, size: 64,
              color: isDark ? AppColors.white.withOpacity(0.2) : AppColors.lightSubtle.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text('Henüz beğenilen not yok.',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.white.withOpacity(0.4) : AppColors.lightSubtle)),
        ]),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.brandPrimary,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        physics: const BouncingScrollPhysics(),
        itemCount: _notes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _LikedNoteCard(note: _notes[i], isDark: isDark),
      ),
    );
  }
}

class _LikedNoteCard extends StatelessWidget {
  final NoteListItem note;
  final bool isDark;

  const _LikedNoteCard({required this.note, required this.isDark});

  IconData get _icon {
    if (note.fileType.contains('pdf')) return Icons.picture_as_pdf_rounded;
    if (note.fileType.contains('image')) return Icons.image_rounded;
    if (note.fileType.contains('word') || note.fileType.contains('document')) return Icons.description_rounded;
    return Icons.insert_drive_file_rounded;
  }

  Color get _color {
    if (note.fileType.contains('pdf')) return Colors.red;
    if (note.fileType.contains('image')) return Colors.blue;
    if (note.fileType.contains('word')) return Colors.indigo;
    return AppColors.lightPrimary;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => MainWrapper.globalKey.currentState?.pushPage(
        NoteDetailPage(noteItem: note, title: note.title, isLiked: true, isSubPage: true),
        title: note.title,
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? AppColors.white.withOpacity(0.06) : AppColors.lightSurface),
          boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: _color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(_icon, color: _color, size: 24),
          ),
          title: Text(note.title,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.n0 : AppColors.lightHeading),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 4),
            if (note.creatorName != null)
              Text(note.creatorName!, style: const TextStyle(fontSize: 12, color: AppColors.lightSubtle)),
            const SizedBox(height: 2),
            Row(children: [
              const Icon(Icons.favorite, size: 12, color: Colors.redAccent),
              const SizedBox(width: 4),
              Text('${note.likeCount}', style: const TextStyle(fontSize: 11, color: AppColors.lightSubtle)),
              if (note.repositoryName != null) ...[
                const SizedBox(width: 10),
                const Icon(Icons.folder_outlined, size: 12, color: AppColors.lightSubtle),
                const SizedBox(width: 4),
                Flexible(child: Text(note.repositoryName!, style: const TextStyle(fontSize: 11, color: AppColors.lightSubtle), overflow: TextOverflow.ellipsis)),
              ],
            ]),
          ]),
        ),
      ),
    );
  }
}

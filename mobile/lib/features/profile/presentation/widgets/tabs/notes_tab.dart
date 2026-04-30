import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:mobile/features/notes/data/repositories/note_repository_impl.dart';
import '../../../../notes/data/models/note_list_item.dart';
import '../../../../notes/presentation/pages/note_detail_page.dart';
import '../../../../navigation/presentation/pages/main_wrapper.dart';

class NotesTab extends StatefulWidget {
  final bool isDark;
  final String? authorName;
  final String? userId;

  const NotesTab({super.key, required this.isDark, this.authorName, this.userId});

  @override
  State<NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<NotesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final NoteRepositoryImpl _noteRepository = NoteRepositoryImpl();
  List<NoteListItem> _notes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final notes = widget.userId != null 
          ? await _noteRepository.getUserNotes(widget.userId!)
          : await _noteRepository.getMyNotes();
      if (mounted) {
        setState(() {
          _notes = notes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Notlar yüklenirken bir hata oluştu.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.brandPrimary),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline,
                size: 48, color: AppColors.lightSubtle),
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: AppColors.lightSubtle)),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _loadNotes,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    if (_notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.note_outlined,
                size: 64,
                color: widget.isDark
                    ? AppColors.white.withOpacity(0.2)
                    : AppColors.lightSubtle.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'Henüz bir not eklemediniz.',
              style: TextStyle(
                fontSize: 15,
                color: widget.isDark
                    ? AppColors.white.withOpacity(0.4)
                    : AppColors.lightSubtle,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotes,
      color: AppColors.brandPrimary,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        physics: const BouncingScrollPhysics(),
        itemCount: _notes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _NoteCard(
          note: _notes[index],
          isDark: widget.isDark,
          authorName: widget.authorName,
          onDelete: widget.userId == null ? () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                title: const Text('Notu Sil',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                content: const Text(
                    'Bu notu silmek istediğinizden emin misiniz?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('İptal',
                        style: TextStyle(color: AppColors.lightSubtle)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Sil',
                        style: TextStyle(color: AppColors.errorPrimary)),
                  ),
                ],
              ),
            );
            if (confirm == true) {
              final ok =
                  await _noteRepository.deleteNote(_notes[index].id);
              if (ok && mounted) {
                setState(() => _notes.removeAt(index));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Not silindi.')),
                );
              }
            }
          } : null,
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final NoteListItem note;
  final bool isDark;
  final String? authorName;
  final VoidCallback? onDelete;

  const _NoteCard({
    required this.note,
    required this.isDark,
    this.authorName,
    this.onDelete,
  });

  IconData _fileIcon(String fileType) {
    if (fileType.contains('pdf')) return Icons.picture_as_pdf_rounded;
    if (fileType.contains('image')) return Icons.image_rounded;
    if (fileType.contains('word') || fileType.contains('document'))
      return Icons.description_rounded;
    return Icons.insert_drive_file_rounded;
  }

  Color _fileColor(String fileType) {
    if (fileType.contains('pdf')) return Colors.red;
    if (fileType.contains('image')) return Colors.blue;
    if (fileType.contains('word')) return Colors.indigo;
    return AppColors.lightPrimary;
  }

  @override
  Widget build(BuildContext context) {
    final color = _fileColor(note.fileType);
    final visibilityLabel = note.visibility.toDisplayString().toUpperCase();
    final visibilityColor = note.visibility == VisibilityType.public
        ? const Color(0xFF059669)
        : const Color(0xFF6366F1);
    final visibilityBg = note.visibility == VisibilityType.public
        ? const Color(0xFFECFDF5)
        : const Color(0xFFEEF2FF);
    final visibilityBorder = note.visibility == VisibilityType.public
        ? const Color(0xFFD1FAE5)
        : const Color(0xFFC7D2FE);

    return InkWell(
      onTap: () {
        MainWrapper.globalKey.currentState?.pushPage(
          NoteDetailPage(noteItem: note, title: note.title, isSubPage: true),
          title: note.title,
        );
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_fileIcon(note.fileType), color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          note.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.n0 : AppColors.lightHeading,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: visibilityBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: visibilityBorder),
                        ),
                        child: Text(
                          visibilityLabel,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: visibilityColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, 
                          color: AppColors.lightSubtle.withOpacity(0.7), size: 12),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(note.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.lightSubtle.withOpacity(0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (note.repositoryName != null) ...[
                        const SizedBox(width: 12),
                        Icon(Icons.folder_outlined, 
                            color: AppColors.lightSubtle.withOpacity(0.7), size: 12),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            note.repositoryName!,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.lightSubtle.withOpacity(0.8),
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(
                icon: Icon(Icons.delete_outline_rounded,
                    color: AppColors.errorPrimary.withOpacity(0.6), size: 22),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 10, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}

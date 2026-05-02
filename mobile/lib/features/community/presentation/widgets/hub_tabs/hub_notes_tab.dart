import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/notes/domain/entities/note_entity.dart';
import 'package:mobile/features/notes/presentation/providers/note_provider.dart';
import 'package:mobile/features/notes/presentation/pages/note_detail_page.dart';
import 'package:mobile/core/enums/visibility_type.dart';

class HubNotesTab extends ConsumerWidget {
  final bool isDark;
  final String? repositoryId;
  final String? communityId;
  const HubNotesTab({super.key, required this.isDark, this.repositoryId, this.communityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (communityId != null) {
      final notesAsync = ref.watch(communityNotesFamilyProvider(communityId!));
      return notesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.brandPrimary),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: AppColors.grey500),
              const SizedBox(height: 12),
              Text('Notlar yüklenemedi.', style: TextStyle(color: AppColors.grey500)),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.invalidate(communityNotesFamilyProvider(communityId!)),
                child: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
        data: (notes) => _buildContent(context, ref, notes),
      );
    }

    // Fallback: repository-scoped notes via global provider (non-community context)
    return _RepositoryNotesTab(isDark: isDark, repositoryId: repositoryId);
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, List<NoteEntity> notes) {
    final theme = Theme.of(context);

    if (notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined, size: 64, color: AppColors.grey500),
            const SizedBox(height: 16),
            Text('Henüz buraya bir not eklenmemiş.', style: TextStyle(color: AppColors.grey500)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(communityNotesFamilyProvider(communityId!)),
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.7,
        ),
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NoteDetailPage(noteId: note.id, noteEntity: note),
              ),
            ),
            child: _buildNoteCard(note, theme),
          );
        },
      ),
    );
  }

  Widget _buildNoteCard(NoteEntity note, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(isDark ? 0.2 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    color: isDark
                        ? AppColors.lightPrimary.withOpacity(0.1)
                        : const Color(0xFFF1F5FF),
                    child: Center(
                      child: Icon(
                        Icons.description,
                        size: 40,
                        color: isDark
                            ? AppColors.lightPrimary
                            : AppColors.lightPrimary.withOpacity(0.5),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        note.fileType.split('/').last.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.white : AppColors.lightHeading,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const CircleAvatar(radius: 8, child: Icon(Icons.person, size: 8)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          note.repositoryName ?? 'Topluluk',
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStat(Icons.calendar_today,
                          '${note.createdAt.day}.${note.createdAt.month}'),
                      _buildStat(Icons.visibility_outlined, note.visibility.toDisplayString()),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
          ),
        ),
      ],
    );
  }
}

// Used when HubNotesTab is opened from a repository context (not community hub)
class _RepositoryNotesTab extends ConsumerStatefulWidget {
  final bool isDark;
  final String? repositoryId;
  const _RepositoryNotesTab({required this.isDark, this.repositoryId});

  @override
  ConsumerState<_RepositoryNotesTab> createState() => _RepositoryNotesTabState();
}

class _RepositoryNotesTabState extends ConsumerState<_RepositoryNotesTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.repositoryId != null) {
        ref.read(noteProvider.notifier).fetchNotes(repositoryId: widget.repositoryId);
      } else {
        ref.read(noteProvider.notifier).clearNotes();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final noteState = ref.watch(noteProvider);

    if (noteState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (noteState.notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined, size: 64, color: AppColors.grey500),
            const SizedBox(height: 16),
            Text('Henüz buraya bir not eklenmemiş.', style: TextStyle(color: AppColors.grey500)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (widget.repositoryId != null) {
          ref.read(noteProvider.notifier).fetchNotes(repositoryId: widget.repositoryId);
        }
      },
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.7,
        ),
        itemCount: noteState.notes.length,
        itemBuilder: (context, index) {
          final note = noteState.notes[index];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NoteDetailPage(noteId: note.id, noteEntity: note),
              ),
            ),
            child: _buildNoteCard(note, theme),
          );
        },
      ),
    );
  }

  Widget _buildNoteCard(NoteEntity note, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(widget.isDark ? 0.2 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    color: widget.isDark
                        ? AppColors.lightPrimary.withOpacity(0.1)
                        : const Color(0xFFF1F5FF),
                    child: Center(
                      child: Icon(
                        Icons.description,
                        size: 40,
                        color: widget.isDark
                            ? AppColors.lightPrimary
                            : AppColors.lightPrimary.withOpacity(0.5),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        note.fileType.split('/').last.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: widget.isDark ? AppColors.white : AppColors.lightHeading,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const CircleAvatar(radius: 8, child: Icon(Icons.person, size: 8)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          note.repositoryName ?? 'Topluluk',
                          style: TextStyle(
                            fontSize: 10,
                            color: widget.isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStat(Icons.calendar_today,
                          '${note.createdAt.day}.${note.createdAt.month}'),
                      _buildStat(Icons.visibility_outlined, note.visibility.toDisplayString()),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14,
            color: widget.isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: widget.isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
          ),
        ),
      ],
    );
  }
}

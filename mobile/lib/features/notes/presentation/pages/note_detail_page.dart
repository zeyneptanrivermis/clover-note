import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../data/models/comment_model.dart';
import '../../data/models/note_list_item.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../domain/entities/note_entity.dart';

class NoteDetailPage extends ConsumerStatefulWidget {
  final String? noteId;
  final NoteEntity? noteEntity;
  final String? title;
  final bool? isLiked;
  final bool? isSaved;

  const NoteDetailPage({
    super.key,
    this.noteId,
    this.noteEntity,
    this.title,
    this.isLiked,
    this.isSaved,
    // Legacy params kept for backward compatibility with callers
    String? author,
    String? date,
    String? description,
    String? likeCount,
    bool? isHandwritten,
    String? repositoryName,
    String? authorAvatarUrl,
  });

  @override
  ConsumerState<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends ConsumerState<NoteDetailPage> {
  NoteListItem? _detail;
  List<CommentModel> _comments = [];
  bool _isLoading = true;
  bool _isLoadingComments = false;
  String? _error;
  bool _isLiked = false;
  int _likeCount = 0;
  bool _isCommenting = false;
  int? _selectedMarker;
  final TextEditingController _commentController = TextEditingController();
  final NoteRepositoryImpl _repo = NoteRepositoryImpl();

  String get _noteId => widget.noteId ?? widget.noteEntity?.id ?? '';

  @override
  void initState() {
    super.initState();
    _isLiked = widget.isLiked ?? false;
    _fetchDetail();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _fetchDetail() async {
    if (_noteId.isEmpty) {
      setState(() { _isLoading = false; _error = 'Not ID bulunamadı.'; });
      return;
    }
    final result = await _repo.getNoteDetail(_noteId);
    if (!mounted) return;
    setState(() {
      _detail = result;
      _isLoading = false;
      if (result != null) {
        _isLiked = result.isLiked;
        _likeCount = result.likeCount;
      }
    });
    if (result != null) {
      _fetchComments();
      _recordView();
    }
  }

  Future<void> _fetchComments() async {
    setState(() => _isLoadingComments = true);
    final comments = await _repo.getComments(_noteId);
    if (!mounted) return;
    setState(() {
      _comments = comments;
      _isLoadingComments = false;
    });
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    final newComment = await _repo.addComment(_noteId, text);
    if (!mounted) return;
    setState(() {
      if (newComment != null) _comments.insert(0, newComment);
      _isCommenting = false;
      _commentController.clear();
    });
  }

  Future<void> _toggleLike() async {
    final result = await _repo.toggleLike(_noteId);
    if (!mounted) return;
    if (result != null) {
      setState(() {
        _isLiked = result['isLiked'] as bool? ?? !_isLiked;
        _likeCount = result['count'] as int? ?? _likeCount;
      });
    } else {
      setState(() {
        _isLiked = !_isLiked;
        _likeCount += _isLiked ? 1 : -1;
      });
    }
  }

  Future<void> _recordView() async {
    await _repo.recordView(_noteId);
  }

  Future<void> _openNoteFile() async {
    if (_detail == null) return;
    final url = Uri.parse(_detail!.fileUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        appBar: CustomAppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_detail == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error ?? 'Not bilgisi yüklenemedi.'),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _fetchDetail, child: const Text('Tekrar Dene')),
            ],
          ),
        ),
      );
    }

    final detail = _detail!;
    final hasRepo = detail.repositoryName != null && detail.repositoryName!.isNotEmpty;
    final hasAvatar = detail.creatorAvatarUrl != null && detail.creatorAvatarUrl!.isNotEmpty;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: CustomAppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 220),
            child: Column(
              children: [
                // Note Main Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withOpacity(isDark ? 0.3 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder.withOpacity(0.5) : AppColors.lightBorder.withOpacity(0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Author Info Header
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundImage: hasAvatar ? NetworkImage(detail.creatorAvatarUrl!) : null,
                              backgroundColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
                              child: !hasAvatar
                                  ? Icon(Icons.person, size: 20, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    detail.creatorName ?? '',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                                    ),
                                  ),
                                  if (hasRepo)
                                    RichText(
                                      text: TextSpan(
                                        text: 'şurada: ',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: detail.repositoryName,
                                            style: TextStyle(
                                              color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    Text(
                                      DateFormat('d MMM yyyy', 'tr').format(detail.createdAt),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'NOT',
                                style: TextStyle(
                                  color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Title and Description
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detail.title,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.white : AppColors.lightHeading,
                              ),
                            ),
                            if (detail.description != null && detail.description!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                detail.description!,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // PDF Preview
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Container(
                          height: 400,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkBackground : AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(24),
                            image: DecorationImage(
                              image: NetworkImage(
                                detail.fileUrl.toLowerCase().contains('.pdf')
                                    ? 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?q=80&w=1000&auto=format&fit=crop'
                                    : detail.fileUrl,
                              ),
                              fit: BoxFit.cover,
                              opacity: 0.6,
                            ),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: (isDark ? AppColors.darkSurface : AppColors.white).withOpacity(0.9),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(
                                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.picture_as_pdf, color: AppColors.lightPrimary, size: 28),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '${detail.title.replaceAll(" ", "_")}.pdf',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            GestureDetector(
                                              onTap: _openNoteFile,
                                              child: Container(
                                                padding: const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: const Icon(Icons.open_in_new, color: AppColors.white, size: 20),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Actions Footer
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: _toggleLike,
                              child: Row(
                                children: [
                                  Icon(
                                    _isLiked ? Icons.favorite : Icons.favorite_border,
                                    color: Colors.redAccent.withOpacity(_isLiked ? 1.0 : 0.8),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text('$_likeCount', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            _buildAction(
                              Icons.chat_bubble,
                              '${_comments.isNotEmpty ? _comments.length : detail.commentCount}',
                              isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                            ),
                            const Spacer(),
                            Icon(Icons.share_outlined, color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle, size: 22),
                            const SizedBox(width: 20),
                            Icon(Icons.bookmark_outline, color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle, size: 22),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Community Section — only if note is in a repository
                if (hasRepo) _buildAboutCommunity(isDark, detail.repositoryName!),

                // Comments Section
                _buildCommentsSection(isDark),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomBottomNavBar(
              currentIndex: 0,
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
          ),
        ],
      ),
    );
  }

  Widget _buildAction(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color.withOpacity(0.8), size: 20),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
      ],
    );
  }

  Widget _buildAboutCommunity(bool isDark, String repoName) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.darkSurface : AppColors.white).withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder.withOpacity(0.3) : AppColors.lightBorder.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Icon(Icons.folder_outlined, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  repoName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                  ),
                ),
                Text(
                  'Bağlı Olduğu Depo',
                  style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsSection(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Yorumlar',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
            ),
          ),
          const SizedBox(height: 12),

          if (_isLoadingComments)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_comments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Henüz yorum yapılmamış.',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            ..._comments.map((c) => _buildCommentItem(
              isDark: isDark,
              userName: c.userName,
              userAvatarUrl: c.userAvatarUrl,
              content: c.content,
              time: DateFormat('d MMM HH:mm', 'tr').format(c.created),
            )),

          const SizedBox(height: 20),

          // Comment Input
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: !_isCommenting
                ? GestureDetector(
                    key: const ValueKey('comment_button'),
                    onTap: () => setState(() => _isCommenting = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_comment_rounded, size: 18, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
                          const SizedBox(width: 8),
                          Text(
                            'Yorum Ekle',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Container(
                    key: const ValueKey('comment_input'),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface.withOpacity(0.9) : AppColors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder.withOpacity(0.3) : AppColors.lightBorder.withOpacity(0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(isDark ? 0.2 : 0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _commentController,
                          maxLines: null,
                          minLines: 1,
                          autofocus: true,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                            height: 1.5,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Düşüncelerini bir not bırak...',
                            hintStyle: TextStyle(
                              fontSize: 15,
                              color: isDark ? AppColors.darkSubtle.withOpacity(0.5) : AppColors.lightSubtle.withOpacity(0.5),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isCommenting = false;
                                  _commentController.clear();
                                });
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              child: const Text('Vazgeç', style: TextStyle(fontWeight: FontWeight.w600)),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _submitComment,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                foregroundColor: AppColors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: const Text('Paylaş', style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem({
    required bool isDark,
    required String userName,
    String? userAvatarUrl,
    required String content,
    required String time,
  }) {
    final hasAvatar = userAvatarUrl != null && userAvatarUrl.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundImage: hasAvatar ? NetworkImage(userAvatarUrl!) : null,
            backgroundColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
            child: !hasAvatar
                ? Icon(Icons.person, size: 14, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder.withOpacity(0.3) : AppColors.lightBorder.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        content,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(time, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class CloverComment {
  final String id;
  final String content;
  final DateTime createdAt;
  final String authorName;
  final String? authorAvatarUrl;
  final List<CloverComment> replies;
  final String? parentCommentId;

  const CloverComment({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.authorName,
    this.authorAvatarUrl,
    this.replies = const [],
    this.parentCommentId,
  });
}

class CloverCommentSection extends StatefulWidget {
  final List<CloverComment> comments;
  final bool isLoading;
  final bool isActionLoading;
  final Function(String content, String? parentCommentId) onSubmit;
  final String? replyingToName;
  final VoidCallback? onCancelReply;

  const CloverCommentSection({
    super.key,
    required this.comments,
    this.isLoading = false,
    this.isActionLoading = false,
    required this.onSubmit,
    this.replyingToName,
    this.onCancelReply,
  });

  @override
  State<CloverCommentSection> createState() => _CloverCommentSectionState();
}

class _CloverCommentSectionState extends State<CloverCommentSection> {
  final TextEditingController _commentController = TextEditingController();
  bool _isCommenting = false;
  String? _activeReplyId;
  String? _activeReplyName;
  final Set<String> _expandedCommentIds = {};

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    widget.onSubmit(text, _activeReplyId);
    setState(() {
      _isCommenting = false;
      _activeReplyId = null;
      _activeReplyName = null;
      _commentController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Yorumlar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.brandPrimary,
                letterSpacing: -0.5,
              ),
            ),
            if (!_isCommenting)
              TextButton.icon(
                onPressed: () => setState(() => _isCommenting = true),
                icon: const Icon(Icons.add_comment_rounded, size: 16),
                label: const Text(
                  'Yorum Ekle',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.brandPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  backgroundColor: AppColors.brandPrimary.withOpacity(0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        if (widget.isLoading && widget.comments.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (widget.comments.isEmpty)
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
          ...widget.comments.where((c) => c.parentCommentId == null).map((c) {
            final isExpanded = _expandedCommentIds.contains(c.id);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCommentItem(
                  isDark: isDark,
                  comment: c,
                ),
                if (c.replies.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 44, bottom: 8),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isExpanded) {
                            _expandedCommentIds.remove(c.id);
                          } else {
                            _expandedCommentIds.add(c.id);
                          }
                        });
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 1,
                            color: AppColors.brandPrimary.withOpacity(0.3),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isExpanded 
                                ? 'Yanıtları Gizle' 
                                : 'Yanıtları Gör (${c.replies.length})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.brandPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isExpanded)
                    Padding(
                      padding: const EdgeInsets.only(left: 44),
                      child: Column(
                        children: c.replies.map((reply) => _buildCommentItem(
                          isDark: isDark,
                          comment: reply,
                          isReply: true,
                        )).toList(),
                      ),
                    ),
                ],
              ],
            );
          }),

        const SizedBox(height: 20),

        // Comment Input
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: !_isCommenting
              ? const SizedBox.shrink()
              : Container(
                  key: const ValueKey('comment_input'),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface.withOpacity(0.9) : AppColors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.5),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_activeReplyName != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.reply_rounded, size: 16, color: AppColors.brandPrimary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '$_activeReplyName kullanıcısına yanıt veriliyor...',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brandPrimary,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 16),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => setState(() {
                                  _activeReplyId = null;
                                  _activeReplyName = null;
                                }),
                              ),
                            ],
                          ),
                        ),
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
                                _activeReplyId = null;
                                _activeReplyName = null;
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
                          if (widget.isActionLoading)
                            const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          else
                            ElevatedButton(
                              onPressed: _handleSubmit,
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
    );
  }

  Widget _buildCommentItem({
    required bool isDark,
    required CloverComment comment,
    bool isReply = false,
  }) {
    final hasAvatar = comment.authorAvatarUrl != null && comment.authorAvatarUrl!.isNotEmpty;
    final time = '${comment.createdAt.day}/${comment.createdAt.month} ${comment.createdAt.hour.toString().padLeft(2, '0')}:${comment.createdAt.minute.toString().padLeft(2, '0')}';
    
    return Padding(
      padding: EdgeInsets.only(bottom: isReply ? 8 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: isReply ? 12 : 14,
            backgroundImage: hasAvatar ? NetworkImage(comment.authorAvatarUrl!) : null,
            backgroundColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
            child: !hasAvatar
                ? Icon(Icons.person, size: isReply ? 12 : 14, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.brandPrimary.withOpacity(0.03),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isReply ? 20 : 4),
                    ),
                    border: Border.all(
                      color: AppColors.brandPrimary.withOpacity(isDark ? 0.3 : 0.4),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            comment.authorName,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: isDark ? AppColors.darkHeading : AppColors.brandPrimary,
                            ),
                          ),
                          Text(time, style: TextStyle(fontSize: 10, color: (isDark ? AppColors.darkSubtle : AppColors.brandPrimary).withOpacity(0.5))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        comment.content,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDark ? AppColors.darkSubtle : AppColors.n800,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isReply)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 4),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _activeReplyId = comment.id;
                          _activeReplyName = comment.authorName;
                          _isCommenting = true;
                        });
                      },
                      child: const Text(
                        'Yanıtla',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

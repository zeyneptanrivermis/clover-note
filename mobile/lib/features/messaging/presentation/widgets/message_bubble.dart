import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../domain/entities/message_entity.dart';

class MessageBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;
  final VoidCallback? onReply;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showReadReceipt;
  final bool showAvatar;
  final bool isFirstInGroup;
  final bool isLastInGroup;
  final Function(String)? onReplyTap;
  final bool isHighlighted;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onReply,
    this.onEdit,
    this.onDelete,
    this.showReadReceipt = false,
    this.showAvatar = true,
    this.isFirstInGroup = true,
    this.isLastInGroup = true,
    this.onReplyTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onLongPress: () => _showOptions(context),
      child: Padding(
        padding: EdgeInsets.only(
          top: isFirstInGroup ? 8 : 2,
          bottom: isLastInGroup ? 8 : 2,
          left: 12,
          right: 12,
        ),
        child: Row(
          mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe) ...[
              SizedBox(
                width: 32,
                child: showAvatar
                    ? CircleAvatar(
                        radius: 14,
                        backgroundColor: AppColors.brandPrimary.withOpacity(0.15),
                        backgroundImage: message.senderAvatarUrl != null
                            ? NetworkImage(message.senderAvatarUrl!)
                            : null,
                        child: message.senderAvatarUrl == null
                            ? Text(
                                message.senderName.isNotEmpty ? message.senderName[0].toUpperCase() : '?',
                                style: const TextStyle(fontSize: 11, color: AppColors.brandPrimary, fontWeight: FontWeight.bold),
                              )
                            : null,
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (message.isDeleted)
                    _buildDeletedBubble(context, isDark)
                  else ...[
                    if (message.replyTo != null)
                      GestureDetector(
                        onTap: () => onReplyTap?.call(message.replyTo!.messageId),
                        child: _buildReplyPreview(context, isDark),
                      ),
                    if (_isShared) _buildSharedContent(context, isDark),
                    if (message.content != null && message.content!.isNotEmpty)
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 500),
                        tween: Tween<double>(begin: 1.0, end: isHighlighted ? 1.05 : 1.0),
                        curve: Curves.elasticOut,
                        builder: (context, scale, child) {
                          return Transform.scale(
                            scale: scale,
                            child: _buildTextBubble(context, isDark),
                          );
                        },
                      ),
                  ],

                  if (isLastInGroup) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message.editedAt == null
                              ? _formatTime(message.sentAt)
                              : '${_formatTime(message.sentAt)} (düzenlendi)',
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? AppColors.n500 : AppColors.n400,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (isMe && showReadReceipt) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.done_all_rounded, size: 12, color: AppColors.brandPrimary),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _isShared =>
      message.type == MessageType.sharedPost ||
      message.type == MessageType.sharedNote ||
      message.type == MessageType.sharedRepository;

  Widget _buildDeletedBubble(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.n800 : AppColors.n100,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? AppColors.n700 : AppColors.n200),
      ),
      child: Text(
        'Bu mesaj silindi',
        style: TextStyle(
          color: isDark ? AppColors.n500 : AppColors.n400,
          fontSize: 13,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildSharedContent(BuildContext context, bool isDark) {
    final icon = message.type == MessageType.sharedNote
        ? Icons.description_outlined
        : message.type == MessageType.sharedRepository
            ? Icons.folder_outlined
            : Icons.dynamic_feed_outlined;

    final label = message.type == MessageType.sharedNote
        ? 'Not'
        : message.type == MessageType.sharedRepository
            ? 'Repo'
            : 'Gönderi';

    return Container(
      width: 220,
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isMe
            ? AppColors.brandPrimary.withOpacity(0.85)
            : (isDark ? AppColors.n800 : AppColors.n100),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMe ? AppColors.brandPrimary : (isDark ? AppColors.n700 : AppColors.n200),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isMe ? Colors.white.withOpacity(0.2) : AppColors.brandPrimary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: isMe ? Colors.white : AppColors.brandPrimary, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isMe ? Colors.white : (isDark ? AppColors.n50 : AppColors.n900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextBubble(BuildContext context, bool isDark) {
    final double topRadius = isFirstInGroup ? 20 : 6;
    final double bottomRadius = isLastInGroup ? 20 : 6;
    final maxWidth = MediaQuery.of(context).size.width * 0.6;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? AppColors.brandPrimary : (isDark ? AppColors.n800 : AppColors.n100),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isMe ? 20 : topRadius),
          topRight: Radius.circular(isMe ? topRadius : 20),
          bottomLeft: Radius.circular(isMe ? 20 : bottomRadius),
          bottomRight: Radius.circular(isMe ? bottomRadius : 20),
        ),
        boxShadow: [
          if (isHighlighted)
            BoxShadow(
              color: AppColors.brandPrimary.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 1,
            )
          else if (!isMe)
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
        ],
      ),
      child: Text(
        message.content!,
        style: TextStyle(
          color: isMe ? Colors.white : (isDark ? AppColors.n50 : AppColors.n900),
          fontSize: 15,
          height: 1.3,
        ),
      ),
    );
  }

  Widget _buildReplyPreview(BuildContext context, bool isDark) {
    final reply = message.replyTo!;
    final maxWidth = MediaQuery.of(context).size.width * 0.6;

    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isMe
            ? Colors.white.withOpacity(0.15)
            : (isDark ? AppColors.white.withOpacity(0.08) : AppColors.black.withOpacity(0.05)),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(10),
          bottomRight: Radius.circular(10),
          topLeft: Radius.circular(4),
          bottomLeft: Radius.circular(4),
        ),
        border: const Border(
          left: BorderSide(color: AppColors.brandPrimary, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            reply.senderName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.brandPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            reply.content ?? _typeLabel(reply.type),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: isMe ? Colors.white : (isDark ? AppColors.white70 : AppColors.n800),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  void _showOptions(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onReply != null)
              ListTile(
                leading: const Icon(Icons.reply_rounded),
                title: const Text('Yanıtla'),
                onTap: () {
                  Navigator.pop(context);
                  onReply?.call();
                },
              ),
            if (message.content != null)
              ListTile(
                leading: const Icon(Icons.copy_rounded),
                title: const Text('Kopyala'),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: message.content!));
                  Navigator.pop(context);
                },
              ),
            if (isMe && onEdit != null && message.content != null && message.type == MessageType.text)
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Duzenle'),
                onTap: () {
                  Navigator.pop(context);
                  onEdit?.call();
                },
              ),
            if (isMe && onDelete != null)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                title: const Text('Sil', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  onDelete?.call();
                },
              ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(MessageType type) {
    switch (type) {
      case MessageType.sharedPost: return '📄 Gönderi';
      case MessageType.sharedNote: return '📝 Not';
      case MessageType.sharedRepository: return '📁 Repo';
      default: return '';
    }
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

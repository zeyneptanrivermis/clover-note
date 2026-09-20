import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/enums/follow_status.dart';
import 'package:mobile/core/models/user_search_result.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/discovery/data/user_search_repository.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../providers/messaging_provider.dart';
import '../widgets/message_bubble.dart';
import 'package:mobile/shared/ui/base/search_input.dart';

class ChatPage extends ConsumerStatefulWidget {
  final String conversationId;
  final String displayName;
  final String? displayAvatarUrl;
  final bool isGroup;
  final MessageRequestStatus? requestStatus;

  const ChatPage({
    super.key,
    required this.conversationId,
    required this.displayName,
    this.displayAvatarUrl,
    this.isGroup = false,
    this.requestStatus,
  });

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  String? _highlightMessageId;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(messagingProvider.notifier).fetchMessages(widget.conversationId);
      if (_isChatVisible()) {
        await ref.read(messagingProvider.notifier).markConversationRead(widget.conversationId);
      }
    });
  }

  @override
  void dispose() {
    try {
      ref.read(messagingProvider.notifier).clearActiveConversation(widget.conversationId);
    } catch (_) {}
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  bool _isChatVisible() {
    final route = ModalRoute.of(context);
    return mounted &&
        route?.isCurrent == true &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  Future<void> _send() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    await ref.read(messagingProvider.notifier).sendText(widget.conversationId, text);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  Future<void> _editMessage(MessageEntity message) async {
    final controller = TextEditingController(text: message.content ?? '');
    final edited = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mesaji duzenle'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 1,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Mesaj'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgec'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (edited == null || edited.isEmpty || edited == message.content) return;
    await ref.read(messagingProvider.notifier).editText(
          widget.conversationId,
          message.id,
          edited,
        );
  }

  Future<void> _showGroupSettings() async {
    await ref.read(messagingProvider.notifier).refreshConversation(widget.conversationId);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode(context) ? AppColors.darkSurface : AppColors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _GroupSettingsSheet(
        conversationId: widget.conversationId,
        currentUserId: ref.read(messagingProvider).currentAppUserId,
      ),
    );
  }

  bool isDarkMode(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  void _scrollToMessage(String messageId) {
    final messages = ref.read(messagingProvider).messages;
    final index = messages.indexWhere((m) => m.id == messageId);
    if (index != -1) {
      // Scroll to the specific message. 
      // Since ListView is not reversed, lower index is at the top.
      // We use a more careful estimate or try to find the offset.
      final offset = index * 120.0; // Increased estimate to account for padding/avatars
      _scrollController.animateTo(
        offset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 600),
        curve: Curves.fastOutSlowIn,
      );
      
      setState(() => _highlightMessageId = messageId);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _highlightMessageId = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(messagingProvider);
    final currentUserId = state.currentAppUserId;
    final isPendingRequest = widget.requestStatus == MessageRequestStatus.pending;

    ref.listen(messagingProvider, (prev, next) {
      if (prev?.messages.length != next.messages.length) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        final lastMessage = next.messages.isNotEmpty ? next.messages.last : null;
        final isIncoming = lastMessage != null &&
            lastMessage.conversationId == widget.conversationId &&
            lastMessage.senderId != next.currentAppUserId;

        if (isIncoming && _isChatVisible()) {
          ref.read(messagingProvider.notifier).markConversationRead(widget.conversationId);
        }
      }
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.white,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: isDark ? AppColors.brandPrimary : AppColors.brandPrimary),
          onPressed: () => Navigator.pop(context),
        ),

        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.brandPrimary.withOpacity(0.15),
              backgroundImage: widget.displayAvatarUrl != null
                  ? NetworkImage(widget.displayAvatarUrl!)
                  : null,
              child: widget.displayAvatarUrl == null
                  ? Text(
                      widget.displayName.isNotEmpty ? widget.displayName[0].toUpperCase() : (widget.isGroup ? '#' : '?'),
                      style: const TextStyle(color: AppColors.brandPrimary, fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.displayName,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.white : AppColors.n900,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (widget.isGroup)
            IconButton(
              icon: const Icon(Icons.info_outline_rounded),
              onPressed: _showGroupSettings,
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Message request banner ───────────────────────────────────
          if (isPendingRequest) _buildRequestBanner(isDark),
          // ── Messages ────────────────────────────────────────────────
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.messages.isEmpty
                    ? Center(
                        child: Text(
                          'Henüz mesaj yok.\nBir şeyler yaz!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.n400, fontSize: 14),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemCount: state.messages.length,
                        itemBuilder: (context, i) {
                          final msg = state.messages[i];
                          final isMe = currentUserId.isNotEmpty && msg.senderId == currentUserId;
                          
                          // Grouping logic
                          final bool isFirstInGroup = i == 0 || state.messages[i - 1].senderId != msg.senderId;
                          final bool isLastInGroup = i == state.messages.length - 1 || state.messages[i + 1].senderId != msg.senderId;
                          
                          final isLastReadOwnMessage = isMe &&
                              msg.isRead &&
                              !state.messages
                                  .skip(i + 1)
                                  .any((m) => m.senderId == currentUserId && m.isRead);

                          return MessageBubble(
                            message: msg,
                            isMe: isMe,
                            showReadReceipt: isLastReadOwnMessage,
                            showAvatar: !isMe && isLastInGroup,
                            isFirstInGroup: isFirstInGroup,
                            isLastInGroup: isLastInGroup,
                            isHighlighted: _highlightMessageId == msg.id,
                            onReplyTap: _scrollToMessage,
                            onReply: () => ref.read(messagingProvider.notifier).setReplyingTo(msg),
                            onEdit: isMe ? () => _editMessage(msg) : null,
                            onDelete: isMe
                                ? () => ref.read(messagingProvider.notifier)
                                    .deleteMessage(widget.conversationId, msg.id)
                                : null,
                          );


                        },
                      ),

          ),
          // ── Reply preview ────────────────────────────────────────────
          if (state.replyingTo != null) _buildReplyBar(isDark, state.replyingTo!),
          // ── Input ────────────────────────────────────────────────────
          if (!isPendingRequest) _buildInputBar(isDark, state.isSending),
        ],
      ),
    );
  }

  Widget _buildRequestBanner(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Colors.orange.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.displayName} sana mesaj göndermek istiyor',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.orange.shade800,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    // Find request by conversation
                    final state = ref.read(messagingProvider);
                    final req = state.messageRequests
                        .where((r) => r.conversationId == widget.conversationId)
                        .firstOrNull;
                    if (req != null) {
                      await ref.read(messagingProvider.notifier).rejectRequest(req.id);
                    }
                    if (mounted) Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                  child: const Text('Reddet'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final state = ref.read(messagingProvider);
                    final req = state.messageRequests
                        .where((r) => r.conversationId == widget.conversationId)
                        .firstOrNull;
                    if (req != null) {
                      await ref.read(messagingProvider.notifier).acceptRequest(req.id);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                  child: const Text('Kabul Et', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReplyBar(bool isDark, MessageEntity replyTarget) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.n50,
        border: Border(top: BorderSide(color: AppColors.brandPrimary.withOpacity(0.5))),
      ),
      child: Row(
        children: [
          Container(width: 3, height: 36, color: AppColors.brandPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  replyTarget.senderName,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.brandPrimary),
                ),
                Text(
                  replyTarget.content ?? '...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: isDark ? AppColors.n300 : AppColors.n600),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: () => ref.read(messagingProvider.notifier).setReplyingTo(null),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar(bool isDark, bool isSending) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.white,
        border: Border(
          top: BorderSide(color: isDark ? AppColors.n800 : AppColors.n200),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.n800 : AppColors.n100,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.brandPrimary.withOpacity(0.6),
                    width: 1.5,
                  ),
                ),
                child: TextField(
                  controller: _textController,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  style: TextStyle(
                    color: isDark ? AppColors.white : AppColors.n900,
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Mesaj yaz...',
                    hintStyle: TextStyle(
                      color: isDark ? AppColors.white38 : AppColors.black38,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: isSending ? null : _send,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandPrimary.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: isSending
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }


}

class _GroupSettingsSheet extends ConsumerStatefulWidget {
  final String conversationId;
  final String currentUserId;

  const _GroupSettingsSheet({
    required this.conversationId,
    required this.currentUserId,
  });

  @override
  ConsumerState<_GroupSettingsSheet> createState() => _GroupSettingsSheetState();
}

class _GroupSettingsSheetState extends ConsumerState<_GroupSettingsSheet> {
  final _searchController = TextEditingController();
  final _searchRepo = UserSearchRepository();
  List<UserSearchResult> _results = [];
  bool _isSearching = false;
  String? _message;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isAdmin(ParticipantEntity p) {
    final role = p.role.toLowerCase();
    return role == '2' || role.contains('admin');
  }

  Future<void> _search(String value, ConversationEntity conversation) async {
    final query = value.trim();
    if (query.length < 2) {
      setState(() {
        _results = [];
        _message = null;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _message = null;
    });

    try {
      final results = await _searchRepo.searchUsers(query, pageSize: 8);
      if (!mounted) return;
      final existingIds = conversation.participants.map((p) => p.userId).toSet();
      setState(() {
        _results = results.where((u) => !existingIds.contains(u.id)).toList();
        _isSearching = false;
        _message = _results.isEmpty ? 'Eklenecek kullanici bulunamadi.' : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _message = 'Kullanici aranamadi.';
      });
    }
  }

  Future<void> _addMember(UserSearchResult user) async {
    if (user.followStatus != FollowStatus.following) {
      setState(() => _message = 'Gruba eklemek icin karsilikli takip gerekli.');
      return;
    }
    final ok = await ref.read(messagingProvider.notifier).addGroupMember(widget.conversationId, user.id);
    if (!mounted) return;
    setState(() {
      _message = ok ? '${user.fullName.isNotEmpty ? user.fullName : user.userName} eklendi.' : 'Uye eklenemedi.';
      _results = _results.where((u) => u.id != user.id).toList();
      _searchController.clear();
    });
  }

  Future<void> _removeMember(ParticipantEntity member) async {
    final ok = await ref.read(messagingProvider.notifier).removeGroupMember(widget.conversationId, member.userId);
    if (!mounted) return;
    setState(() => _message = ok ? '${member.name} gruptan cikarildi.' : 'Uye cikarilamadi.');
  }

  Future<void> _leaveGroup() async {
    final ok = await ref.read(messagingProvider.notifier).leaveConversation(widget.conversationId);
    if (!mounted) return;
    Navigator.pop(context);
    if (ok && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(messagingProvider);
    final conversation = state.conversations
        .where((c) => c.id == widget.conversationId)
        .firstOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (conversation == null) {
      return const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final currentMember = conversation.participants
        .where((p) => p.userId == widget.currentUserId)
        .firstOrNull;
    final canManageMembers = currentMember != null && _isAdmin(currentMember);

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => SafeArea(
        top: false,
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.n400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              conversation.displayName(widget.currentUserId),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.white : AppColors.n900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${conversation.participants.length} uye',
              style: TextStyle(color: AppColors.n500),
            ),
            if (conversation.isSubscriptionRequired)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(Icons.workspace_premium_outlined, size: 18, color: Colors.orange.shade700),
                    const SizedBox(width: 6),
                    Text('Abonelikli DM grubu', style: TextStyle(color: Colors.orange.shade800)),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            if (canManageMembers) ...[
              SearchInput(
                controller: _searchController,
                onChanged: (v) => _search(v, conversation),
                hintText: 'Uye ekle...',
              ),
              if (_results.isNotEmpty)
                ..._results.map((u) {
                  final canAdd = u.followStatus == FollowStatus.following;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundImage: u.avatarUrl != null ? NetworkImage(u.avatarUrl!) : null,
                      child: u.avatarUrl == null
                          ? Text((u.fullName.isNotEmpty ? u.fullName : u.userName).characters.first.toUpperCase())
                          : null,
                    ),
                    title: Text(u.fullName.isNotEmpty ? u.fullName : u.userName),
                    subtitle: Text(canAdd ? '@${u.userName}' : 'Karsilikli takip gerekli'),
                    trailing: Icon(canAdd ? Icons.add_circle_outline : Icons.lock_outline),
                    onTap: () => _addMember(u),
                  );
                }),
              const SizedBox(height: 12),
            ],
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_message!, style: TextStyle(color: AppColors.n600)),
              ),
            Text(
              'Uyeler',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.white : AppColors.n900,
              ),
            ),
            const SizedBox(height: 8),
            ...conversation.participants.map((p) {
              final isMe = p.userId == widget.currentUserId;
              final memberIsAdmin = _isAdmin(p);
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundImage: p.avatarUrl != null ? NetworkImage(p.avatarUrl!) : null,
                  child: p.avatarUrl == null
                      ? Text(p.name.isNotEmpty ? p.name.characters.first.toUpperCase() : '?')
                      : null,
                ),
                title: Text('${p.name}${isMe ? ' (Sen)' : ''}'),
                subtitle: Text(memberIsAdmin ? 'Admin' : 'Uye'),
                trailing: canManageMembers && !isMe && !memberIsAdmin
                    ? IconButton(
                        icon: const Icon(Icons.person_remove_outlined, color: Colors.red),
                        onPressed: () => _removeMember(p),
                      )
                    : null,
              );
            }),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _leaveGroup,
              icon: const Icon(Icons.logout_rounded, color: Colors.red),
              label: const Text('Gruptan ayril', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

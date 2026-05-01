import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/models/user_search_result.dart';
import 'package:mobile/core/enums/follow_status.dart';
import 'package:mobile/core/constants/storage_keys.dart';
import 'package:mobile/core/services/storage_service.dart';
import 'package:mobile/features/discovery/data/user_search_repository.dart';
import 'package:mobile/shared/ui/layout/custom_app_bar.dart';
import 'package:mobile/shared/ui/layout/custom_bottom_nav_bar.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import '../providers/messaging_provider.dart';
import '../widgets/conversation_tile.dart';
import 'chat_page.dart';
import '../../domain/entities/conversation_entity.dart';
import 'package:mobile/shared/ui/base/search_input.dart';




class ConversationsPage extends ConsumerStatefulWidget {
  final bool isSubPage;
  const ConversationsPage({super.key, this.isSubPage = false});

  @override
  ConsumerState<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends ConsumerState<ConversationsPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(messagingProvider.notifier).fetchConversations();
      ref.read(messagingProvider.notifier).fetchMessageRequests();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(messagingProvider);
    final currentUserId = state.currentAppUserId;

    final conversations = _query.isEmpty
        ? state.conversations
        : state.conversations
            .where((c) => c.displayName(currentUserId).toLowerCase().contains(_query.toLowerCase()))
            .toList();

    return Scaffold(
      backgroundColor: AppColors.bgPrimary(context),
      floatingActionButton: FloatingActionButton(
        elevation: 4,
        backgroundColor: AppColors.brandPrimary,
        onPressed: () => _showCreateGroupSheet(context, isDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.edit_note_rounded, color: Colors.white, size: 30),
      ),
      appBar: widget.isSubPage
          ? const CustomAppBar()
          : AppBar(
              backgroundColor: AppColors.bgPrimary(context),
              elevation: 0,
              toolbarHeight: 70,
              title: Text(
                'Mesajlar',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                  letterSpacing: -0.5,
                  color: isDark ? AppColors.white : AppColors.n900,
                ),
              ),
              centerTitle: false,
            ),
      bottomNavigationBar: widget.isSubPage
          ? CustomBottomNavBar(
              currentIndex: -1,
              isHubOpen: false,
              onTap: (index) {
                Navigator.pop(context);
                MainWrapper.globalKey.currentState?.switchToTab(index);
              },
              onAddTap: () {
                Navigator.pop(context);
                MainWrapper.globalKey.currentState?.openHub();
              },
            )
          : null,

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.bgSecondary(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Mesajlarda ara...',
                        hintStyle: TextStyle(
                          color: AppColors.lightBody.withOpacity(0.5),
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.lightPrimary,
                          size: 20,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),


          // ── Message request banner ───────────────────────────────────
          if (state.messageRequests.isNotEmpty)
            _MessageRequestBanner(
              count: state.pendingRequestCount,
              isDark: isDark,
              onTap: () => _showRequestsSheet(context, state, isDark),
            ),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : conversations.isEmpty
                    ? _buildEmpty(isDark)
                    : RefreshIndicator(
                        onRefresh: () async {
                          await ref.read(messagingProvider.notifier).fetchConversations();
                          await ref.read(messagingProvider.notifier).fetchMessageRequests();
                        },
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(0, 8, 0, 100),
                          itemCount: conversations.length,
                          separatorBuilder: (_, __) => Padding(
                            padding: const EdgeInsets.only(left: 82),
                            child: Divider(
                              height: 1,
                              color: isDark ? AppColors.n800.withOpacity(0.5) : AppColors.n100,
                            ),
                          ),
                          itemBuilder: (context, i) {
                            final conv = conversations[i];
                            return ConversationTile(
                              conversation: conv,
                              currentUserId: currentUserId,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatPage(
                                    conversationId: conv.id,
                                    displayName: conv.displayName(currentUserId),
                                    displayAvatarUrl: conv.displayAvatar(currentUserId),
                                    isGroup: conv.type == ConvType.group,
                                    requestStatus: conv.requestStatus,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }







  void _showCreateGroupSheet(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CreateGroupSheet(
        isDark: isDark,
        onCreate: ({
          required String name,
          required List<String> memberIds,
          required bool isSubscriptionRequired,
        }) async {
          final conv = await ref.read(messagingProvider.notifier).createGroup(
                name: name,
                memberUserIds: memberIds,
                isSubscriptionRequired: isSubscriptionRequired,
              );
          if (conv != null && context.mounted) {
            Navigator.pop(context);
            final currentUserId = ref.read(messagingProvider).currentAppUserId;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatPage(
                  conversationId: conv.id,
                  displayName: conv.displayName(currentUserId),
                  displayAvatarUrl: conv.displayAvatar(currentUserId),
                  isGroup: true,
                  requestStatus: conv.requestStatus,
                ),
              ),
            );
          }
        },
      ),
    );
  }

  void _showRequestsSheet(BuildContext context, MessagingState state, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (_, scrollController) => Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.n400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Mesaj İstekleri',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.white : AppColors.n900,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: state.messageRequests.length,
                itemBuilder: (_, i) {
                  final req = state.messageRequests[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.brandPrimary.withOpacity(0.15),
                              backgroundImage: req.senderAvatarUrl != null
                                  ? NetworkImage(req.senderAvatarUrl!)
                                  : null,
                              child: req.senderAvatarUrl == null
                                  ? Text(req.senderName.isNotEmpty ? req.senderName[0].toUpperCase() : '?',
                                      style: const TextStyle(color: AppColors.brandPrimary))
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(req.senderName,
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? AppColors.white : AppColors.n900)),
                                  if (req.previewContent != null)
                                    Text(req.previewContent!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 13, color: AppColors.n500)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final ok = await ref.read(messagingProvider.notifier).rejectRequest(req.id);
                                  if (ok && context.mounted) Navigator.pop(context);
                                },
                                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                child: const Text('Reddet'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final ok = await ref.read(messagingProvider.notifier).acceptRequest(req.id);
                                  if (ok && context.mounted) Navigator.pop(context);
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandPrimary),
                                child: const Text('Kabul Et', style: TextStyle(color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                        Divider(color: isDark ? AppColors.n800 : AppColors.n100),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: AppColors.n400),
          const SizedBox(height: 16),
          Text(
            'Henüz mesajın yok',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.n300 : AppColors.n600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Bir kullanıcının profilinden mesaj gönderebilirsin',
            style: TextStyle(fontSize: 13, color: AppColors.n400),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _MessageRequestBanner extends StatelessWidget {
  final int count;
  final bool isDark;
  final VoidCallback onTap;

  const _MessageRequestBanner({required this.count, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.mark_chat_unread_outlined, color: Colors.orange.shade700, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$count mesaj isteği var',
                style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.w600),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.orange.shade700),
          ],
        ),
      ),
    );
  }
}

class _CreateGroupSheet extends StatefulWidget {
  final bool isDark;
  final Future<void> Function({
    required String name,
    required List<String> memberIds,
    required bool isSubscriptionRequired,
  }) onCreate;

  const _CreateGroupSheet({
    required this.isDark,
    required this.onCreate,
  });

  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  final _searchRepo = UserSearchRepository();
  final List<UserSearchResult> _selected = [];
  List<UserSearchResult> _results = [];
  bool _isSubscriptionRequired = false;
  bool _isSearching = false;
  bool _isCreating = false;
  String? _error;
  String? _currentUserName;

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    StorageService().read(StorageKeys.userName).then((value) {
      if (mounted) setState(() => _currentUserName = value?.toLowerCase());
    });
  }

  Future<void> _search(String value) async {
    final query = value.trim();
    if (query.length < 2) {
      setState(() {
        _results = [];
        _error = null;
      });
      return;
    }

    if (_currentUserName != null && query.toLowerCase() == _currentUserName) {
      setState(() {
        _results = [];
        _error = 'Kendini gruba ekleyemezsin. Eklemek istedigin diger kisiyi ara.';
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _error = null;
    });

    try {
      final results = await _searchRepo.searchUsers(query, pageSize: 8);
      if (!mounted) return;
      setState(() {
        _results = results
            .where((u) => !_selected.any((s) => s.id == u.id))
            .toList();
        _isSearching = false;
        _error = _results.isEmpty
            ? 'Sonuc yok. Kullanici adini kontrol et veya baska bir kisi ara.'
            : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _error = 'Kullanici aranamadi.';
      });
    }
  }

  Future<void> _create() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _error = 'Grup adi zorunlu.');
      return;
    }
    if (_selected.isEmpty) {
      setState(() => _error = 'En az bir kisi sec.');
      return;
    }

    setState(() {
      _isCreating = true;
      _error = null;
    });

    await widget.onCreate(
      name: _nameController.text.trim(),
      memberIds: _selected.map((u) => u.id).toList(),
      isSubscriptionRequired: _isSubscriptionRequired,
    );

    if (mounted) setState(() => _isCreating = false);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final isDark = widget.isDark;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, bottom + 16),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
              'Grup DM olustur',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.white : AppColors.n900,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Grup adi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isSubscriptionRequired,
              onChanged: (v) => setState(() => _isSubscriptionRequired = v),
              title: const Text('Abonelikli DM grubu'),
              subtitle: const Text('Katilimcilara abonelik gerektiren davet gider.'),
            ),
            if (_selected.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _selected.map((u) {
                  return Chip(
                    label: Text(u.fullName.isNotEmpty ? u.fullName : u.userName),
                    onDeleted: () => setState(() => _selected.removeWhere((s) => s.id == u.id)),
                  );
                }).toList(),
              ),
            const SizedBox(height: 10),
            SearchInput(
              controller: _searchController,
              onChanged: _search,
              hintText: 'Kisi ara...',
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _results.length,
                itemBuilder: (_, i) {
                  final user = _results[i];
                  final canSelect = user.followStatus == FollowStatus.following;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                      child: user.avatarUrl == null
                          ? Text((user.fullName.isNotEmpty ? user.fullName : user.userName)
                              .characters
                              .first
                              .toUpperCase())
                          : null,
                    ),
                    title: Text(user.fullName.isNotEmpty ? user.fullName : user.userName),
                    subtitle: Text(
                      user.userName.isNotEmpty
                          ? '@${user.userName}${canSelect ? '' : ' - once karsilikli takip gerekli'}'
                          : (canSelect ? '' : 'Once karsilikli takip gerekli'),
                    ),
                    trailing: Icon(
                      canSelect ? Icons.add_circle_outline : Icons.lock_outline,
                      color: canSelect ? null : AppColors.n400,
                    ),
                    onTap: () {
                      if (!canSelect) {
                        setState(() => _error = 'Grup DM icin kullaniciyla karsilikli takipte olmalisin.');
                        return;
                      }
                      setState(() {
                        _selected.add(user);
                        _results.removeAt(i);
                        _searchController.clear();
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCreating ? null : _create,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isCreating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Olustur', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

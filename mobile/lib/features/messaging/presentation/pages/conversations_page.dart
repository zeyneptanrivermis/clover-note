import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../providers/messaging_provider.dart';
import '../widgets/conversation_tile.dart';
import 'chat_page.dart';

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
    final conversations = _query.isEmpty
        ? state.conversations
        : state.conversations
            .where((c) => c.otherUserName.toLowerCase().contains(_query.toLowerCase()))
            .toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: widget.isSubPage
          ? null
          : AppBar(
              backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
              elevation: 0,
              title: Text(
                'Mesajlar',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: isDark ? AppColors.white : AppColors.n900,
                ),
              ),
              centerTitle: false,
            ),
      body: Column(
        children: [
          if (widget.isSubPage) SliverPageLayout.box(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Ara...',
                prefixIcon: const Icon(Icons.search, size: 20),
                filled: true,
                fillColor: isDark ? AppColors.n800 : AppColors.n100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : conversations.isEmpty
                    ? _buildEmpty(isDark)
                    : RefreshIndicator(
                        onRefresh: () => ref.read(messagingProvider.notifier).fetchConversations(),
                        child: ListView.separated(
                          padding: EdgeInsets.only(
                            bottom: widget.isSubPage
                                ? MediaQuery.of(context).padding.bottom + 80
                                : 0,
                          ),
                          itemCount: conversations.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: isDark ? AppColors.n800 : AppColors.n100,
                            indent: 70,
                          ),
                          itemBuilder: (context, i) {
                            final conv = conversations[i];
                            return ConversationTile(
                              conversation: conv,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatPage(
                                    conversationId: conv.id,
                                    otherUserName: conv.otherUserName,
                                    otherUserAvatarUrl: conv.otherUserAvatarUrl,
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

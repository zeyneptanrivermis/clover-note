import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../widgets/notification_item.dart';
import '../controllers/notification_controller.dart' show NotificationLoadStatus;
import '../providers/notification_provider.dart';
import '../../data/models/notification_model.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../../repository/presentation/pages/invitation_detail_page.dart';
import '../../../community/presentation/pages/community_invitation_detail_page.dart';
import '../../../messaging/presentation/pages/chat_page.dart';
import '../../../messaging/presentation/providers/messaging_provider.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  final bool isSubPage;
  const NotificationsPage({super.key, this.isSubPage = false});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationControllerProvider).loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SliverPageLayout.box(context),
                _buildFilterChips(),
                const SizedBox(height: 24),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: widget.isSubPage
                          ? MediaQuery.of(context).padding.bottom + 80
                          : 0,
                    ),
                    child: _buildContent(),
                  ),
                ),
              ],
            ),
          ),

          if (!widget.isSubPage) ...[
            // Floating App Bar
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: CustomAppBar(selectedAction: AppBarAction.notifications),
            ),

            // Custom Bottom Nav Bar
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: CustomBottomNavBar(
                currentIndex: -1,
                isHubOpen: false,
                onTap: (index) {
                  if (Navigator.of(context).canPop()) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                  MainWrapper.globalKey.currentState?.switchToTab(index);
                },
                onAddTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContent() {
    final state = ref.watch(notificationControllerProvider).state;

    if (state.status == NotificationLoadStatus.loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.lightPrimary),
      );
    }

    if (state.status == NotificationLoadStatus.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.lightSubtle),
            const SizedBox(height: 16),
            Text(
              'Bildirimler yüklenemedi',
              style: TextStyle(color: AppColors.lightSubtle, fontSize: 16),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => ref.read(notificationControllerProvider).loadNotifications(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lightPrimary,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    final unread = state.unreadNotifications;
    final read = state.readNotifications;

    if (unread.isEmpty && read.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none_rounded, size: 64, color: AppColors.lightSubtle.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'Henüz bildirim yok',
              style: TextStyle(
                color: AppColors.lightSubtle,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Yeni bildirimler burada görünecek',
              style: TextStyle(
                color: AppColors.lightSubtle.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      physics: const BouncingScrollPhysics(),
      children: [
        if (unread.isNotEmpty) ...[
          _buildSectionHeader('YENİ', onAction: () => ref.read(notificationControllerProvider).markAllAsRead()),
          const SizedBox(height: 16),
          ...unread.map((n) => _buildNotificationItem(n)),
        ],
        if (read.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildSectionHeader('DAHA ÖNCE'),
          const SizedBox(height: 16),
          ...read.map((n) => _buildNotificationItem(n)),
        ],
      ],
    );
  }

  Widget _buildFollowRequestActions(NotificationModel n) {
    return _FollowRequestActions(
      onAccept: () async {
        final ok = await ref
            .read(notificationControllerProvider)
            .acceptFollowRequest(n.actorId, n.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ok ? 'Takip isteği kabul edildi.' : 'İşlem başarısız.')),
          );
        }
      },
      onReject: () async {
        final ok = await ref
            .read(notificationControllerProvider)
            .rejectFollowRequest(n.actorId, n.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ok ? 'Takip isteği reddedildi.' : 'İşlem başarısız.')),
          );
        }
      },
    );
  }

  Widget _buildDmGroupInviteActions(NotificationModel n) {
    return _FollowRequestActions(
      onAccept: () async {
        final conv = await ref
            .read(messagingProvider.notifier)
            .refreshConversation(n.referenceId);
        await ref.read(notificationControllerProvider).markAsRead(n.id);
        if (!mounted || conv == null) return;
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
      },
      onReject: () async {
        final ok = await ref
            .read(messagingProvider.notifier)
            .leaveConversation(n.referenceId);
        await ref.read(notificationControllerProvider).markAsRead(n.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ok ? 'Grup daveti reddedildi.' : 'Islem basarisiz.')),
          );
        }
      },
    );
  }

  Widget _buildNotificationItem(NotificationModel n) {
    NotificationType type;
    switch (n.type) {
      case 'follow':
      case 'follow_request':
      case 'follow_request_accepted':
      case 'follow_request_rejected':
      case 'follow_request_accepted':
      case 'follow_request_rejected':
      case 'like':
      case 'NoteLiked':
        type = NotificationType.social;
        break;
      case 'invite':
      case 'RepositoryInvitation':
      case 'CommunityInvitation':
      case 'dm_group_invite':
      case 'paid_dm_group_invite':
      case 'NoteShared':
        type = NotificationType.invite;
        break;
      case 'academic':
      case 'exam':
        type = NotificationType.academic;
        break;
      default:
        type = NotificationType.system;
    }

    String category;
    switch (n.type) {
      case 'follow':
      case 'follow_request':
      case 'follow_request_accepted':
      case 'follow_request_rejected':
      case 'follow_request_accepted':
      case 'follow_request_rejected':
        category = 'Takip';
        break;
      case 'like':
      case 'NoteLiked':
        category = 'Beğeni';
        break;
      case 'invite':
      case 'RepositoryInvitation':
      case 'CommunityInvitation':
      case 'dm_group_invite':
      case 'paid_dm_group_invite':
      case 'NoteShared':
        category = 'Davet';
        break;
      case 'academic':
      case 'exam':
        category = 'Akademik';
        break;
      default:
        category = 'Bilgi';
    }

    return NotificationItem(
      type: type,
      category: category,
      avatarUrl: n.actorAvatarUrl ?? '',
      title: n.title,
      subtitle: n.message ?? '',
      timeAgo: n.timeAgo,
      isUnread: !n.isRead,
      trailingAction: n.type == 'follow_request'
          ? _buildFollowRequestActions(n)
          : (n.type == 'dm_group_invite' || n.type == 'paid_dm_group_invite')
            ? _buildDmGroupInviteActions(n)
          : (n.type == 'follow_request_accepted' || n.type == 'follow_request_rejected')
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (n.type == 'follow_request_accepted' ? AppColors.successPrimary : AppColors.errorPrimary).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  n.type == 'follow_request_accepted' ? 'Kabul Edildi' : 'Reddedildi',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: n.type == 'follow_request_accepted' ? AppColors.successPrimary : AppColors.errorPrimary,
                  ),
                ),
              )
            : null,
      onTap: () {
        if (!n.isRead) {
          ref.read(notificationControllerProvider).markAsRead(n.id);
        }
        if ((n.type == 'dm_group_invite' || n.type == 'paid_dm_group_invite') && n.referenceId.isNotEmpty) {
          ref.read(messagingProvider.notifier).refreshConversation(n.referenceId).then((conv) {
            if (!mounted || conv == null) return;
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
          });
        } else if (n.type == 'RepositoryInvitation' && n.referenceId.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  InvitationDetailPage(invitationId: n.referenceId),
            ),
          ).then((_) {
            if (mounted) {
              ref.read(notificationControllerProvider).loadNotifications();
            }
          });
        } else if (n.type == 'CommunityInvitation' && n.referenceId.isNotEmpty) {
           Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CommunityInvitationDetailPage(invitationId: n.referenceId),
            ),
          ).then((_) {
            if (mounted) {
              ref.read(notificationControllerProvider).loadNotifications();
            }
          });
        }
      },
    );
  }

  Widget _buildFilterChips() {
    final filters = ['Tümü', 'Akademik', 'Sosyal', 'Davetler'];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = ref.watch(notificationControllerProvider).state.selectedFilter == filters[index];
          return GestureDetector(
            onTap: () => ref.read(notificationControllerProvider).setFilter(filters[index]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.lightPrimary : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.lightPrimary : AppColors.lightBorder,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.lightPrimary.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  filters[index],
                  style: TextStyle(
                    color: isSelected ? AppColors.white : AppColors.lightSubtle,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onAction}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.lightSubtle,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            letterSpacing: 1.5,
          ),
        ),
        if (onAction != null)
          GestureDetector(
            onTap: onAction,
            child: const Text(
              'Tümünü okundu işaretle',
              style: TextStyle(
                color: AppColors.lightPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}

class _FollowRequestActions extends StatefulWidget {
  final Future<void> Function() onAccept;
  final Future<void> Function() onReject;
  const _FollowRequestActions({required this.onAccept, required this.onReject});

  @override
  State<_FollowRequestActions> createState() => _FollowRequestActionsState();
}

class _FollowRequestActionsState extends State<_FollowRequestActions> {
  bool _loading = false;

  Future<void> _handle(Future<void> Function() action) async {
    if (_loading) return;
    setState(() => _loading = true);
    await action();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 36,
        child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.lightPrimary))),
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.lightPrimary),
              foregroundColor: AppColors.lightPrimary,
              padding: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => _handle(widget.onReject),
            child: const Text('Reddet', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.lightPrimary,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => _handle(widget.onAccept),
            child: const Text('Kabul Et', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}








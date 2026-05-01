import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'dart:async';
import 'package:mobile/core/services/signalr_service.dart';
import 'package:mobile/features/notifications/presentation/providers/notification_provider.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/shared/ui/widgets/top_notification.dart';
import '../../../feed/presentation/pages/feed_page.dart';
import '../../../discovery/presentation/pages/discovery_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../create_hub/presentation/pages/create_hub_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../../../community/presentation/pages/community_discovery_page.dart';
import '../../../calendar/presentation/pages/academic_calendar_page.dart';
import '../../../messaging/presentation/pages/conversations_page.dart';
import '../../../messaging/presentation/providers/messaging_provider.dart';
import '../../../notes/presentation/pages/note_detail_page.dart';
import '../../../messaging/presentation/pages/chat_page.dart';


import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/network.dart';

class MainWrapper extends ConsumerStatefulWidget {
  MainWrapper({Key? key}) : super(key: key ?? globalKey);

  static final GlobalKey<_MainWrapperState> globalKey =
      GlobalKey<_MainWrapperState>();

  @override
  ConsumerState<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends ConsumerState<MainWrapper> {
  int _currentIndex = 0;
  bool _isHubOpen = false;
  bool _isMenuVisible = true;
  Widget? _subPage;
  String _subPageTitle = 'CloverNote';
  bool _subPageShowBack = true;
  String? _avatarUrl;
  StreamSubscription? _notificationSub;

  @override
  void initState() {
    super.initState();
    _loadAvatar();
    _listenToNotifications();
    Future.microtask(() => SignalRService.instance.connect());
    Future.microtask(() => ref.read(notificationControllerProvider.notifier).loadNotifications());
    Future.microtask(() => ref.read(messagingProvider.notifier).fetchConversations());
  }

  void _listenToNotifications() {
    _notificationSub = SignalRService.instance.onNotification.listen((data) {
      if (!mounted) return;
      
      final type = data['type']?.toString();
      if (type == 'direct_message') return;
      
      final title = data['title'] ?? 'Yeni Bildirim';
      final message = data['message'] ?? '';
      final referenceType = data['referenceType']?.toString();
      final referenceId = data['referenceId']?.toString();
      final actorName = data['actorName']?.toString() ?? 'Sohbet';

      TopNotification.show(
        context: context,
        title: title,
        message: message,
        icon: _getIconForType(type),
        onTap: () {
          _handleNotificationNavigation(referenceType, referenceId, actorName);
        },
      );
    });
  }


  IconData _getIconForType(String? type) {
    switch (type) {
      case 'like':
        return Icons.favorite_rounded;
      case 'comment':
        return Icons.comment_rounded;
      case 'follow':
        return Icons.person_add_rounded;
      case 'message':
        return Icons.message_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  void _handleNotificationNavigation(String? referenceType, String? referenceId, String displayName) {
    if (referenceId == null || referenceId.isEmpty) {
      pushPage(const NotificationsPage(isSubPage: true), title: 'Bildirimler');
      return;
    }

    switch (referenceType) {
      case 'Note':
        pushPage(NoteDetailPage(noteId: referenceId), title: 'Not Detayı');
        break;
      case 'Conversation':
      case 'Message':
        pushPage(ChatPage(conversationId: referenceId, displayName: displayName), title: 'Mesajlar');
        break;
      default:
        pushPage(const NotificationsPage(isSubPage: true), title: 'Bildirimler');
    }
  }



  Future<void> _loadAvatar() async {
    final avatar = await DioClient.instance.storage.read('user_avatar');
    if (mounted) {
      setState(() {
        _avatarUrl = avatar;
      });
    }
  }

  void refreshAvatar() {
    _loadAvatar();
  }

  final List<Widget> _pages = [
    const FeedPage(),
    const DiscoveryPage(),
    const SizedBox(),
    const CommunityDiscoveryPage(),
    const ProfilePage(),
  ];

  void _onTabTapped(int index) {
    if (index == 2) {
      _toggleHub();
      return;
    }
    if (_subPage != null) {
      closeSubPage();
    }
    if (_isHubOpen) {
      _toggleHub();
    }
    setState(() {
      _currentIndex = index;
      _subPage = null;
      _isMenuVisible = true;
    });
  }

  void switchToTab(int index) {
    if (index >= 0 && index < _pages.length) {
      if (_subPage != null) closeSubPage();
      if (_isHubOpen) _toggleHub();
      if (_currentIndex == index && _isMenuVisible && _subPage == null) return;
      setState(() {
        _currentIndex = index;
        _subPage = null;
        _isMenuVisible = true;
      });
    }
  }

  void openHub() {
    setState(() {
      _isHubOpen = true;
      _isMenuVisible = true;
    });
  }

  void _toggleHub() {
    setState(() {
      _isHubOpen = !_isHubOpen;
      if (_isHubOpen) _isMenuVisible = true;
    });
  }

  void pushPage(Widget page, {String? title, bool showBack = true}) {
    setState(() {
      _subPage = page;
      _subPageTitle = title ?? 'CloverNote';
      _subPageShowBack = showBack;
      _isMenuVisible = true;
    });
  }

  void closeSubPage() {
    setState(() {
      _subPage = null;
      _subPageShowBack = true;
    });
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final unreadCount = ref.watch(notificationControllerProvider).state.unreadCount;
    final directUnreadCount = ref.watch(messagingProvider).totalUnread;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return PopScope(
      canPop: _subPage == null && !_isHubOpen,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (_isHubOpen) {
          _toggleHub();
          return;
        }
        if (_subPage != null) {
          closeSubPage();
          return;
        }
      },
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: isDark
                ? AppColors.darkBackground
                : AppColors.lightBackground,
            body: NotificationListener<ScrollUpdateNotification>(
              onNotification: (notification) {
                final double? delta = notification.scrollDelta;
                if (delta != null && delta.abs() > 2) {
                  if (delta > 0 && _isMenuVisible) {
                    setState(() => _isMenuVisible = false);
                  } else if (delta < 0 && !_isMenuVisible) {
                    setState(() => _isMenuVisible = true);
                  }
                }
                return false;
              },
              child: Stack(
                children: [
                  IndexedStack(index: _currentIndex, children: _pages),
                  if (_subPage != null)
                    Positioned.fill(
                      child: Container(
                        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                        child: _subPage!,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Custom App Bar with Animation
          if (!_isHubOpen)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: _isMenuVisible ? 0 : 4,
                vertical: 0,
              ),
              child: AnimatedScale(
                scale: _isMenuVisible ? 1.0 : 0.96,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
                child: SafeArea(
                  child: CustomAppBar(
                    title: _subPageShowBack ? _subPageTitle : 'CloverNote',
                    leading: (_subPage != null && _subPageShowBack)
                        ? GestureDetector(
                            onTap: closeSubPage,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkPrimary.withOpacity(0.1)
                                    : AppColors.lightPrimary.withOpacity(0.05),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 16,
                                color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                              ),
                            ),
                          )
                        : null,
                    avatarUrl: _avatarUrl,
                    actions: [
                            // DM
                            GestureDetector(
                              onTap: () {
                                if (_subPage is ConversationsPage) {
                                  closeSubPage();
                                } else {
                                  pushPage(
                                    const ConversationsPage(isSubPage: true),
                                    showBack: false,
                                  );
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeInOut,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: (_subPage is ConversationsPage)
                                      ? primaryColor.withOpacity(0.15)
                                      : AppColors.transparent,
                                  shape: BoxShape.circle,
                                ),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Icon(
                                      Icons.forum_outlined,
                                      color: primaryColor,
                                      size: 22,
                                    ),
                                    if (directUnreadCount > 0)
                                      Positioned(
                                        top: -5,
                                        right: -6,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          constraints: const BoxConstraints(minWidth: 16, minHeight: 14),
                                          child: Text(
                                            directUnreadCount > 99 ? '99+' : '+$directUnreadCount',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 8,
                                              fontWeight: FontWeight.bold,
                                              height: 1.2,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            // Takvim
                            GestureDetector(
                              onTap: () {
                                if (_subPage is AcademicCalendarPage) {
                                  closeSubPage();
                                } else {
                                  pushPage(
                                    const AcademicCalendarPage(isSubPage: true),
                                    showBack: false,
                                  );
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeInOut,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: (_subPage is AcademicCalendarPage)
                                      ? primaryColor.withOpacity(0.15)
                                      : AppColors.transparent,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.calendar_today_outlined,
                                  color: primaryColor,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            // Bildirimler
                            GestureDetector(
                              onTap: () {
                                if (_subPage is NotificationsPage) {
                                  closeSubPage();
                                } else {
                                  pushPage(
                                    const NotificationsPage(isSubPage: true),
                                    showBack: false,
                                  );
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeInOut,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: (_subPage is NotificationsPage)
                                      ? primaryColor.withOpacity(0.15)
                                      : AppColors.transparent,
                                  shape: BoxShape.circle,
                                ),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Icon(
                                      Icons.notifications_outlined,
                                      color: primaryColor,
                                      size: 22,
                                    ),
                                    if (unreadCount > 0)
                                      Positioned(
                                        top: -5,
                                        right: -6,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          constraints: const BoxConstraints(minWidth: 16, minHeight: 14),
                                          child: Text(
                                            unreadCount > 99 ? '99+' : '+$unreadCount',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 8,
                                              fontWeight: FontWeight.bold,
                                              height: 1.2,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            if (_currentIndex == 4) ...[
                              const SizedBox(width: 2),
                              // Ayarlar — sadece profil sekmesinde
                              GestureDetector(
                                onTap: () {
                                  MainWrapper.globalKey.currentState
                                      ?.pushPage(const SettingsPage());
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeInOut,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: (_subPage is SettingsPage)
                                        ? primaryColor.withOpacity(0.15)
                                        : AppColors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.settings_outlined,
                                    color: primaryColor,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(width: 6),
                          ],
                  ),
                ),
              ),
            ),
          ),

          // Custom Bottom Nav Bar with Shrink Animation
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: _isMenuVisible ? 0 : 4,
                vertical: 0,
              ),
              child: AnimatedScale(
                scale: _isMenuVisible ? 1.0 : 0.96,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
                child: CustomBottomNavBar(
                  currentIndex: _currentIndex,
                  isHubOpen: _isHubOpen,
                  onTap: _onTabTapped,
                  onAddTap: _toggleHub,
                ),
              ),
            ),
          ),

          // Hub Overlay
          if (_isHubOpen)
            Positioned.fill(child: CreateHubPage(onClose: _toggleHub)),
        ],
      ),
    );
  }
}

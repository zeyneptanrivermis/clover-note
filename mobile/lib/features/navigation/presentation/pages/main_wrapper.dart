import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'dart:async';
import 'package:mobile/core/services/signalr_service.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../feed/presentation/pages/feed_page.dart'; // Ana Sayfa
import '../../../discovery/presentation/pages/discovery_page.dart'; // Keşfet
import '../../../profile/presentation/pages/profile_page.dart'; // Profil
import '../../../create_hub/presentation/pages/create_hub_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../../../community/presentation/pages/community_discovery_page.dart';
import '../../../calendar/presentation/pages/academic_calendar_page.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/network.dart';

class MainWrapper extends StatefulWidget {
  MainWrapper({Key? key}) : super(key: key ?? globalKey);

  static final GlobalKey<_MainWrapperState> globalKey =
      GlobalKey<_MainWrapperState>();

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;
  bool _isHubOpen = false;
  bool _isMenuVisible = true;
  Widget? _subPage;
   String? _avatarUrl;
   final _storage = DioClient.instance.storage;
   StreamSubscription? _notificationSub;
 
   @override
   void initState() {
     super.initState();
     _loadAvatar();
     _listenToNotifications();
   }
 
   void _listenToNotifications() {
     _notificationSub = SignalRService.instance.onNotification.listen((data) {
       if (!mounted) return;
       final title = data['title'] ?? 'Yeni Bildirim';
       final message = data['message'] ?? '';
 
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
           duration: const Duration(seconds: 4),
           backgroundColor: AppColors.brandPrimary,
           behavior: SnackBarBehavior.floating,
           margin: const EdgeInsets.only(bottom: 90, left: 16, right: 16),
           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
           content: Column(
             mainAxisSize: MainAxisSize.min,
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
               if (message.isNotEmpty)
                 Padding(
                   padding: const EdgeInsets.only(top: 2),
                   child: Text(message,
                       maxLines: 2,
                       overflow: TextOverflow.ellipsis,
                       style: const TextStyle(fontSize: 11, color: Colors.white70)),
                 ),
             ],
           ),
           action: SnackBarAction(
             label: 'Gör',
             textColor: Colors.white,
             onPressed: () {
               Navigator.push(
                 context,
                 MaterialPageRoute(builder: (context) => const NotificationsPage()),
               );
             },
           ),
         ),
       );
     });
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
    const FeedPage(), // 0: Ana Sayfa
    const DiscoveryPage(), // 1: Keşfet (Original restored)
    const SizedBox(), // 2: Placeholder for FAB (Upload)
    const CommunityDiscoveryPage(), // 3: Topluluklar (Groups icon)
    const ProfilePage(), // 4: Profil
  ];

  void _onTabTapped(int index) {
    if (index == 2) {
      _toggleHub();
      return;
    }
    
    // Alt sayfa açıksa, sekme değiştirildiğinde kapat
    if (_subPage != null) {
      closeSubPage();
    }

    if (_isHubOpen) {
      _toggleHub();
    }
    setState(() {
      _currentIndex = index;
      _subPage = null; // Sekme değiştirildiğinde sub-page'i (Ayarlar vb.) kapat
      _isMenuVisible = true;
    });
  }

  void switchToTab(int index) {
    if (index >= 0 && index < _pages.length) {
      if (_subPage != null) closeSubPage(); // Alt sayfayı kapat
      if (_isHubOpen) _toggleHub();
      if (_currentIndex == index && _isMenuVisible && _subPage == null) return;
      setState(() {
        _currentIndex = index;
        _subPage = null; // Sekme değiştirildiğinde sub-page'i kapat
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
      if (_isHubOpen)
        _isMenuVisible = true; // Ensure visibility when hub is open
    });
  }

  void pushPage(Widget page) {
    setState(() {
      _subPage = page;
      _isMenuVisible = true;
    });
  }

   void closeSubPage() {
     setState(() {
       _subPage = null;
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

        // App bar and content here

        // Custom App Bar with Animation
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AnimatedSlide(
            offset: _isMenuVisible ? Offset.zero : const Offset(0, -1.2),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
            child: SafeArea(
              child: CustomAppBar(
                leading: _subPage != null 
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                      onPressed: closeSubPage,
                    ) 
                  : null,
                avatarUrl: _avatarUrl,
                actions: _currentIndex == 4
                    ? [
                        IconButton(
                          icon: Icon(
                            Icons.calendar_today_outlined,
                            color: isDark
                                ? AppColors.darkPrimary
                                : AppColors.lightPrimary,
                            size: 20,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const AcademicCalendarPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(
                            Icons.notifications_outlined,
                            color: isDark
                                ? AppColors.darkPrimary
                                : AppColors.lightPrimary,
                            size: 22,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NotificationsPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(
                            Icons.settings_outlined,
                            color: isDark
                                ? AppColors.darkPrimary
                                : AppColors.lightPrimary,
                            size: 22,
                          ),
                          onPressed: () {
                            MainWrapper.globalKey.currentState
                                ?.pushPage(const SettingsPage());
                          },
                        ),
                      ]
                    : null,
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









import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/ui/widgets/custom_bottom_nav_bar.dart';
import '../feed/presentation/pages/feed_page.dart'; // Ana Sayfa
import '../discovery/presentation/pages/discovery_page.dart'; // Keşfet
import '../repos/presentation/pages/repos_page.dart'; // Depo
import '../profile/presentation/pages/profile_page.dart'; // Profil

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  static final GlobalKey<_MainWrapperState> globalKey = GlobalKey<_MainWrapperState>();

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const FeedPage(),      // 0: Ana Sayfa
    const DiscoveryPage(), // 1: Keşfet
    const SizedBox(),      // 2: Placeholder for FAB (Upload)
    const ReposPage(),     // 3: Depo
    const ProfilePage(),   // 4: Profil
  ];

  void _onTabTapped(int index) {
    if (index == 2) {
      // Handle FAB click
      return;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  void switchToTab(int index) {
    if (index >= 0 && index < _pages.length) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDarkPrimary,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: CustomFloatingActionButton(
          onPressed: () {
            // Handle Upload Action
            showModalBottomSheet(
              context: context,
              backgroundColor: AppColors.bgDarkSecondary,
              builder: (context) => Container(
                height: 200,
                padding: const EdgeInsets.all(24),
                child: const Column(
                  children: [
                    Text(
                      'Yeni Not Yükle', 
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Yükleme özelliği yakında gelecek!',
                      style: TextStyle(color: AppColors.textSecondary),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

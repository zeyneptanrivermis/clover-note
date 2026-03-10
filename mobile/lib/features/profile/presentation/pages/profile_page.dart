import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/profile_header.dart';
import '../widgets/tabs/overview_tab.dart';
import '../widgets/tabs/activity_tab.dart';
import '../widgets/tabs/saved_tab.dart';
import '../widgets/tabs/liked_tab.dart';
import '../widgets/tabs/repositories_tab.dart';
import '../widgets/tabs/communities_tab.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _firstName;
  String? _lastName;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _tabController = TabController(length: 6, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  Future<void> _loadUserData() async {
    final storage = DioClient.instance.storage;
    final firstName = await storage.read(key: 'first_name');
    final lastName = await storage.read(key: 'last_name');
    if (mounted) {
      setState(() {
        _firstName = firstName;
        _lastName = lastName;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildTab(String text, int index) {
    final isSelected = _tabController.index == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tab(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? AppColors.darkPrimary.withOpacity(0.15)
                  : AppColors.lightPrimary.withOpacity(0.1))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected
                ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                : (isDark ? Colors.white.withOpacity(0.5) : Colors.grey),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return NestedScrollView(
      physics: const BouncingScrollPhysics(),
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          const SliverToBoxAdapter(
            child: SizedBox(height: 64),
          ), // Global header space
          SliverToBoxAdapter(
            child: ProfileHeader(
              isDark: isDark,
              firstName: _firstName,
              lastName: _lastName,
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverTabDelegate(
              child: Container(
                color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                  indicatorWeight: 2,
                  dividerColor: Colors.transparent,
                  tabAlignment: TabAlignment.start,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  tabs: [
                    _buildTab('Genel Bakış', 0),
                    _buildTab('Kaydedilenler', 1),
                    _buildTab('Beğenilenler', 2),
                    _buildTab('Depolar', 3),
                    _buildTab('Topluluklar', 4),
                    _buildTab('Aktivite', 5),
                  ],
                ),
              ),
            ),
          ),
        ];
      },
      body: TabBarView(
        controller: _tabController,
        children: [
          OverviewTab(isDark: isDark),
          SavedTab(isDark: isDark),
          LikedTab(isDark: isDark),
          RepositoriesTab(isDark: isDark),
          CommunitiesTab(isDark: isDark),
          ActivityTab(isDark: isDark),
        ],
      ),
    );
  }
}

class _SliverTabDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SliverTabDelegate({required this.child});

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(_SliverTabDelegate oldDelegate) {
    return true;
  }
}

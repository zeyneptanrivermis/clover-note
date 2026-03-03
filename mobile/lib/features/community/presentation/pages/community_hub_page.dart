import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/custom_app_bar.dart';
import '../../../../shared/ui/widgets/custom_bottom_nav_bar.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../widgets/hub_tabs/hub_feed_tab.dart';
import '../widgets/hub_tabs/hub_notes_tab.dart';
import '../widgets/hub_tabs/hub_qa_tab.dart';
import '../widgets/hub_tabs/hub_polls_tab.dart';
import '../widgets/hub_tabs/hub_about_tab.dart';
import '../widgets/community_header.dart';

class CommunityHubPage extends StatefulWidget {
  final String communityName;
  final String? communityImage;

  const CommunityHubPage({
    super.key,
    this.communityName = 'Physics Community',
    this.communityImage,
  });

  @override
  State<CommunityHubPage> createState() => _CommunityHubPageState();
}

class _CommunityHubPageState extends State<CommunityHubPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildTab(String text, int index, bool isDark) {
    final isSelected = _tabController.index == index;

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

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
          NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: CommunityHeader(
                    name: widget.communityName,
                    image: widget.communityImage,
                    description: 'Kuantum mekaniğinin temellerini, dalga-parçacık ikiliğini ve ileri teorik çerçeveleri keşfediyoruz. ⚛️',
                    onBack: () => Navigator.pop(context),
                    onMore: () {
                      // Show more options
                    },
                    onJoinTap: () {
                      // Handle join action
                    },
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                      TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        indicatorColor: Colors.transparent,
                        indicatorWeight: 0.01,
                        dividerColor: Colors.transparent,
                        tabAlignment: TabAlignment.start,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                        tabs: [
                          _buildTab('Akış', 0, isDark),
                          _buildTab('Notlar', 1, isDark),
                          _buildTab('Soru-Cevap', 2, isDark),
                          _buildTab('Anketler', 3, isDark),
                          _buildTab('Hakkında', 4, isDark),
                        ],
                      ),
                    isDark: isDark,
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                HubFeedTab(isDark: isDark),
                HubNotesTab(isDark: isDark),
                HubQATab(isDark: isDark),
                HubPollsTab(isDark: isDark),
                HubAboutTab(isDark: isDark),
              ],
            ),
          ),

          // AppBar removed as it is now part of the header
          /*
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomAppBar(
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.lightPrimary,
                  size: 20,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          */

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomBottomNavBar(
              currentIndex: 3,
              isHubOpen: false,
              onTap: (index) {
                Navigator.popUntil(context, (route) => route.isFirst);
                MainWrapper.globalKey.currentState?.switchToTab(index);
              },
              onAddTap: () {
                 Navigator.popUntil(context, (route) => route.isFirst);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 2
          ? Padding(
              padding: const EdgeInsets.only(bottom: 70),
              child: FloatingActionButton.extended(
                onPressed: () {},
                backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                  side: BorderSide(
                    color: AppColors.lightPrimary.withOpacity(0.2),
                  ),
                ),
                icon: const Icon(
                  Icons.add_comment,
                  color: AppColors.lightPrimary,
                  size: 20,
                ),
                label: const Text(
                  'Soru Sor',
                  style: TextStyle(
                    color: AppColors.lightPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar, {required this.isDark});

  final Widget _tabBar;
  final bool isDark;

  @override
  double get minExtent => 64;
  @override
  double get maxExtent => 64;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return isDark != oldDelegate.isDark || _tabBar != oldDelegate._tabBar;
  }
}
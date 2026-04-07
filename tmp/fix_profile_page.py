import sys
import re

file_path = r'c:\Users\zeynep\Desktop\AcademicNotesPlatform\mobile\lib\features\profile\presentation\pages\profile_page.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Define the replacement for the NestedScrollView conflict
# We want to keep the "Stashed changes" version but fix some details

# Conflict 1: NestedScrollView
upstream_pattern = re.escape('<<<<<<< Updated upstream') + r'.*?' + re.escape('=======')
stashed_pattern = re.escape('=======') + r'.*?' + re.escape('>>>>>>> Stashed changes')

# I will do a more targeted string replacement for the big block
target_big_block = """<<<<<<< Updated upstream
        NestedScrollView(
          physics: const BouncingScrollPhysics(),
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverPageLayout(),
              SliverToBoxAdapter(
                child: ProfileHeader(
                  isDark: isDark,
                  firstName: _firstName,
                  lastName: _lastName,
                  avatarUrl: _avatarUrl,
                  bio: _bio,
                  departmentName: _departmentName,
                  isOwnProfile: widget.userId == null,
                  followerCount: _followerCount,
                  followingCount: _followingCount,
                  followStatus: _followStatus,
                  isFollowLoading: _isFollowLoading,
                  onFollowTap: _handleFollowTap,
                  onFollowersTap: () {
                    if (_currentProfileUserId != null) {
                      MainWrapper.globalKey.currentState?.pushPage(
                        FollowListPage(
                          userId: _currentProfileUserId!,
                          isFollowers: true,
                          isOwnProfile: widget.userId == null,
                          onRefresh: _loadProfile, // Yeni eklendi
                        ),
                      );
                    }
                  },
                  onFollowingTap: () {
                    if (_currentProfileUserId != null) {
                      MainWrapper.globalKey.currentState?.pushPage(
                        FollowListPage(
                          userId: _currentProfileUserId!,
                          isFollowers: false,
                          isOwnProfile: widget.userId == null,
                          onRefresh: _loadProfile, // Yeni eklendi
                        ),
                      );
                    }
                  },
                  onAvatarTap: widget.userId == null ? _showImageSourceDialog : null,
                  onSettingsTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EditProfilePage(),
                      ),
                    );
                    if (result == true) {
                      _loadProfile();
                    }
                  },
                  userName: _userName,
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
                        overlayColor: WidgetStateProperty.all(AppColors.transparent),
                        splashFactory: NoSplash.splashFactory,
                        indicatorColor: isDark ? AppColors.brandPrimary : AppColors.brandPrimary,
                        indicatorWeight: 2,
                        dividerColor: AppColors.transparent,
                      tabAlignment: TabAlignment.start,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                      tabs: [
                        _buildTab('Genel Bakış', 0),
                        if (widget.userId == null) ...[
                          _buildTab('Notlarım', 1),
                          _buildTab('Depolarım', 2),
                          _buildTab('Kaydedilenler', 3),
                          _buildTab('Beğenilenler', 4),
                          _buildTab('Topluluklar', 5),
                          _buildTab('Aktivite', 6),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ];
          },
=======
          NestedScrollView(
            physics: const BouncingScrollPhysics(),
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                const SliverAppBarSpacer(),
                SliverToBoxAdapter(
                  child: ProfileHeader(
                    isDark: isDark,
                    firstName: _firstName,
                    lastName: _lastName,
                    username: _username,
                    avatarUrl: _avatarUrl,
                    bio: _bio,
                    departmentName: _departmentName,
                    isOwnProfile: isOwnProfile,
                    followerCount: _followerCount,
                    followingCount: _followingCount,
                    followStatus: _followStatus,
                    isFollowLoading: _isFollowLoading,
                    onFollowTap: _handleFollowTap,
                    onAvatarTap: isOwnProfile ? _showImageSourceDialog : null,
                    onFollowersTap: _openFollowersList,
                    onFollowingTap: _openFollowingList,
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverTabDelegate(
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkBackground
                            : AppColors.lightBackground,
                        border: Border(
                          bottom: BorderSide(
                            color: isDark
                                ? AppColors.white.withOpacity(0.05)
                                : AppColors.lightBorder.withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        dividerColor: Colors.transparent,
                        overlayColor: WidgetStateProperty.all(Colors.transparent), // Remove splash shadow on click
                        indicator: UnderlineTabIndicator(
                          borderSide: BorderSide(
                            color: AppColors.brandPrimary,
                            width: 2.0,
                          ),
                          insets: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        tabAlignment: TabAlignment.start,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        labelPadding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        tabs: [
                          _buildTab('Genel Bakış', 0),
                          if (isOwnProfile) ...[
                            _buildTab('Notlarım', 1),
                            _buildTab('Kaydedilenler', 2),
                            _buildTab('Beğenilenler', 3),
                            _buildTab('Depolar', 4),
                            _buildTab('Topluluklar', 5),
                            _buildTab('Aktivite', 6),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ];
            },
>>>>>>> Stashed changes"""

replacement_big_block = """          NestedScrollView(
            physics: const BouncingScrollPhysics(),
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                const SliverAppBarSpacer(),
                SliverToBoxAdapter(
                  child: ProfileHeader(
                    isDark: isDark,
                    firstName: _firstName,
                    lastName: _lastName,
                    username: _username,
                    avatarUrl: _avatarUrl,
                    bio: _bio,
                    departmentName: _departmentName,
                    isOwnProfile: isOwnProfile,
                    followerCount: _followerCount,
                    followingCount: _followingCount,
                    followStatus: _followStatus,
                    isFollowLoading: _isFollowLoading,
                    onFollowTap: _handleFollowTap,
                    onAvatarTap: isOwnProfile ? _showImageSourceDialog : null,
                    onFollowersTap: _openFollowersList,
                    onFollowingTap: _openFollowingList,
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverTabDelegate(
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkBackground
                            : AppColors.lightBackground,
                        border: Border(
                          bottom: BorderSide(
                            color: isDark
                                ? AppColors.white.withOpacity(0.05)
                                : AppColors.lightBorder.withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        dividerColor: Colors.transparent,
                        overlayColor: WidgetStateProperty.all(Colors.transparent),
                        indicator: UnderlineTabIndicator(
                          borderSide: const BorderSide(
                            color: AppColors.brandPrimary,
                            width: 2.0,
                          ),
                          insets: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        tabAlignment: TabAlignment.start,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                        tabs: [
                          _buildTab('Genel Bakış', 0),
                          if (isOwnProfile) ...[
                            _buildTab('Notlarım', 1),
                            _buildTab('Kaydedilenler', 2),
                            _buildTab('Beğenilenler', 3),
                            _buildTab('Depolar', 4),
                            _buildTab('Topluluklar', 5),
                            _buildTab('Aktivite', 6),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ];
            },"""

# Use a more flexible replace that ignores minor whitespace issues if possible
# But since write_to_file content was generated from view_file, it should match exactly.

new_content = content.replace(target_big_block, replacement_big_block)

# Check if anything changed
if new_content == content:
    print("No match found for big block. Trying regex...")
    # Try a regex that matches the start and end of the conflict
    pattern = re.escape('<<<<<<< Updated upstream') + r'.*?' + re.escape('>>>>>>> Stashed changes')
    new_content = re.sub(pattern, replacement_big_block, content, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(new_content)

print("Replacement complete.")

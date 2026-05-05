import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class ProfileHeader extends StatelessWidget {
  final bool isDark;
  final String? firstName;
  final String? lastName;
  final String? username;
  final String? avatarUrl;
  final String? bio;
  final String? departmentName;
  final VoidCallback? onAvatarTap;
  final int followerCount;
  final int followingCount;
  final int postCount;
  final int noteCount;
  final bool isOwnProfile;
  final int followStatus; // 0: None, 1: Pending, 2: Following
  final bool isFollowLoading;
  final VoidCallback? onFollowTap;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onFollowingTap;
  final VoidCallback? onMessageTap;

  const ProfileHeader({
    super.key,
    required this.isDark,
    this.firstName,
    this.lastName,
    this.username,
    this.avatarUrl,
    this.bio,
    this.departmentName,
    this.onAvatarTap,
    this.followerCount = 0,
    this.followingCount = 0,
    this.postCount = 0,
    this.noteCount = 0,
    this.isOwnProfile = true,
    this.followStatus = 0,
    this.isFollowLoading = false,
    this.onFollowTap,
    this.onFollowersTap,
    this.onFollowingTap,
    this.onMessageTap,
  });

  @override
  Widget build(BuildContext context) {
    final int shareCount = postCount + noteCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Spacing is now handled by AppBarSpacer in the parent page

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildAvatar(),
              const SizedBox(width: 24),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem(context, shareCount.toString(), 'Paylaşım'),
                    GestureDetector(
                      onTap: onFollowersTap,
                      behavior: HitTestBehavior.opaque,
                      child: _buildStatItem(context, followerCount.toString(), 'Takipçi'),
                    ),
                    GestureDetector(
                      onTap: onFollowingTap,
                      behavior: HitTestBehavior.opaque,
                      child: _buildStatItem(context, followingCount.toString(), 'Takip'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        // Let's place the follow button below the stats if it's not our profile
        if (!isOwnProfile) ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildFollowButton(),
          ),
        ],

        const SizedBox(height: 12),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (username != null && username!.isNotEmpty)
                _buildUsername(context),
              const SizedBox(height: 2),
              _buildName(context),
              if (departmentName != null && departmentName!.isNotEmpty) ...[
                const SizedBox(height: 2),
                _buildDepartment(context),
              ],
              const SizedBox(height: 4),
              _buildBio(context),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildAvatar() {
    return GestureDetector(
      onTap: onAvatarTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.lightSurface,
            backgroundImage: (avatarUrl != null && avatarUrl!.isNotEmpty)
                ? NetworkImage(avatarUrl!)
                : null,
            child: (avatarUrl == null || avatarUrl!.isEmpty)
                ? Icon(Icons.person, size: 40, color: AppColors.n400)
                : null,
          ),
          if (isOwnProfile)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2937),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.n0, width: 2),
                ),
                child: const Icon(Icons.camera_alt, size: 14, color: AppColors.n0),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsAndFollow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(context, '0', 'Post'),
        GestureDetector(
          onTap: onFollowersTap,
          child: _buildStatItem(context, followerCount.toString(), 'Takipçi'),
        ),
        GestureDetector(
          onTap: onFollowingTap,
          child: _buildStatItem(context, followingCount.toString(), 'Takip'),
        ),
      ],
    );
  }

  Widget _buildFollowButton() {
    if (isOwnProfile) return const SizedBox.shrink();

    final bool isFollowing = followStatus == 2;
    final bool isPending = followStatus == 1;
    final bool showLightButton = isFollowing || isPending;

    final followBtn = ElevatedButton(
      onPressed: isFollowLoading ? null : onFollowTap,
      style: ElevatedButton.styleFrom(
        backgroundColor:
            showLightButton ? AppColors.lightSurface : AppColors.darkSurface,
        foregroundColor:
            showLightButton ? AppColors.lightHeading : AppColors.n0,
        elevation: showLightButton ? 0 : 4,
        shadowColor: showLightButton
            ? AppColors.transparent
            : AppColors.darkSurface.withOpacity(0.3),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: showLightButton
              ? BorderSide(color: AppColors.lightBorder)
              : BorderSide.none,
        ),
      ),
      child: isFollowLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.lightSubtle),
            )
          : Text(
              isFollowing ? 'Takiptesin' : (isPending ? 'İstek Gönderildi' : 'Takip Et'),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
    );

    if (onMessageTap == null) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: followBtn,
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton.icon(
            onPressed: onMessageTap,
            icon: const Icon(Icons.chat_bubble_outline, size: 15),
            label: const Text('Mesaj',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            style: OutlinedButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
          ),
          const SizedBox(width: 8),
          followBtn,
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary(context),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textPrimary(context).withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildName(BuildContext context) {
    final String fullName =
        (firstName != null && lastName != null && firstName!.isNotEmpty)
            ? '$firstName $lastName'
            : (firstName ?? '');

    return Text(
      fullName,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary(context),
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildUsername(BuildContext context) {
    return Text(
      username ?? '',
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary(context),
      ),
    );
  }

  Widget _buildDepartment(BuildContext context) {
    if (departmentName == null || departmentName!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Text(
      departmentName!,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.n500,
      ),
    );
  }

  Widget _buildBio(BuildContext context) {
    if (bio == null || bio!.isEmpty) return const SizedBox.shrink();
    return Text(
      bio!,
      style: TextStyle(
        fontSize: 14.5,
        color: AppColors.textPrimary(context).withOpacity(0.8),
        height: 1.5,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),

        // Avatar + Stats Row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_buildAvatar(), _buildStatsAndFollow(context)],
          ),
        ),

        const SizedBox(height: 16),

        // Name, Username, Bio, Department
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildName(context),
              if (username != null && username!.isNotEmpty) ...[
                const SizedBox(height: 2),
                _buildUsername(context),
              ],
              const SizedBox(height: 4),
              _buildDepartment(context),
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
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.n0,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.n950.withOpacity(0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 46,
              backgroundColor: AppColors.lightSurface,
              backgroundImage: (avatarUrl != null && avatarUrl!.isNotEmpty)
                  ? NetworkImage(avatarUrl!)
                  : null,
              child: (avatarUrl == null || avatarUrl!.isEmpty)
                  ? Icon(Icons.person, size: 40, color: AppColors.n400)
                  : null,
            ),
          ),
          if (isOwnProfile)
            Positioned(
              bottom: 6,
              right: 6,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.successPrimary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.n0, width: 3),
                ),
                child: Icon(Icons.camera_alt, size: 12, color: AppColors.n0),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsAndFollow(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: onFollowingTap,
                  child: _buildStatItem(context, followingCount.toString(), 'Takip'),
                ),
                const SizedBox(width: 24),
                GestureDetector(
                  onTap: onFollowersTap,
                  child: _buildStatItem(context, followerCount.toString(), 'Takipçi'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildFollowButton(),
        ],
      ),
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
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary(context),
            letterSpacing: -0.5,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.textSecondary(context),
            letterSpacing: 0.5,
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
        fontSize: 24,
        fontWeight: FontWeight.w900,
        color: AppColors.textPrimary(context),
        letterSpacing: -0.8,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildUsername(BuildContext context) {
    return Text(
      '@$username',
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.brandPrimary,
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
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary(context),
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

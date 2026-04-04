import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/domain/user/user.dart';

class ProfileHeader extends StatelessWidget {
  final bool isDark;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final String? bio;
  final String? departmentName;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onSettingsTap;
  final int followerCount;
  final int followingCount;
  final int noteCount;
  final bool isOwnProfile;
  final int followStatus; // 0: None, 1: Pending, 2: Following
  final bool isFollowLoading;
  final VoidCallback? onFollowTap;

  const ProfileHeader({
    super.key, 
    required this.isDark,
    this.firstName,
    this.lastName,
    this.avatarUrl,
    this.bio,
    this.departmentName,
    this.onAvatarTap,
    this.onSettingsTap,
    this.followerCount = 0,
    this.followingCount = 0,
    this.noteCount = 0,
    this.isOwnProfile = true,
    this.followStatus = 0,
    this.isFollowLoading = false,
    this.onFollowTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),

        // Profile Info Row (Avatar & Stats/Follow)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_buildAvatar(), _buildStatsAndFollow()],
          ),
        ),

        const SizedBox(height: 16),

        // Name, Bio, and Badges
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNameAndVerified(),
              const SizedBox(height: 2),
              _buildDepartment(),
              const SizedBox(height: 12),
              _buildBio(),
              const SizedBox(height: 16),
              _buildBadgeChips(),
            ],
          ),
        ),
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

  Widget _buildStatsAndFollow() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildStatItem(followerCount.toString(), 'Followers'),
                const SizedBox(width: 16),
                _buildStatItem(noteCount.toString(), 'Notes'),
                const SizedBox(width: 16),
                _buildStatItem(followingCount.toString(), 'Following'),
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
    if (isOwnProfile) {
      return ElevatedButton.icon(
        onPressed: onSettingsTap,
        icon: const Icon(Icons.edit, size: 16),
        label: const Text(
          'DÃ¼zenle',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lightSurface,
          foregroundColor: AppColors.lightHeading,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      );
    }

    final bool isFollowing = followStatus == 2;
    final bool isPending = followStatus == 1;
    final bool showLightButton = isFollowing || isPending;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: ElevatedButton(
        onPressed: isFollowLoading ? null : onFollowTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: showLightButton ? AppColors.lightSurface : AppColors.darkSurface,
          foregroundColor: showLightButton ? AppColors.lightHeading : AppColors.n0,
          elevation: showLightButton ? 0 : 4,
          shadowColor: showLightButton ? AppColors.transparent : AppColors.darkSurface.withOpacity(0.3),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.lightSubtle),
              )
            : Text(
                isFollowing ? 'Takiptesin' : (isPending ? 'Ä°stek GÃ¶nderildi' : 'Takip Et'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: isDark ? AppColors.n0 : AppColors.lightHeading,
            letterSpacing: -0.5,
          ),
        ),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w700,
            color: AppColors.lightSubtle,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

  Widget _buildNameAndVerified() {
    final String fullName = (firstName != null && lastName != null && firstName!.isNotEmpty) 
        ? '$firstName $lastName' 
        : (firstName ?? '');

    return Row(
      children: [
        Expanded(
          child: Text(
            fullName,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: isDark ? AppColors.n0 : AppColors.lightHeading,
              letterSpacing: -0.8,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.verified, color: AppColors.darkSurface, size: 20),
      ],
    );
  }

  Widget _buildDepartment() {
    return Text(
      departmentName ?? '',
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.lightPrimary,
      ),
    );
  }

  Widget _buildBio() {
    return Text(
      bio ?? 'PhD Candidate focusing on Algebraic Topology. Sharing my weekly lecture notes and research summaries.',
      style: TextStyle(
        fontSize: 14.5,
        color: isDark
            ? AppColors.n0.withOpacity(0.7)
            : AppColors.lightBody,
        height: 1.5,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildBadgeChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        BadgeChip(
          label: 'TOP CONTRIBUTOR',
          bgColor: AppColors.n100, 
          textColor: AppColors.lightPrimary,
          borderColor: AppColors.transparent,
        ),
        BadgeChip(
          label: 'RESEARCHER',
          bgColor: AppColors.n50, 
          textColor: AppColors.lightSubtle, 
          borderColor: AppColors.transparent,
        ),
      ],
    );
  }
}










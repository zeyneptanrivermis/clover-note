import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class ProfileHeader extends StatelessWidget {
  final bool isDark;
  final String? firstName;
  final String? lastName;
<<<<<<< Updated upstream
  final String? userName;
=======
  final String? username;
>>>>>>> Stashed changes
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

  const ProfileHeader({
    super.key,
    required this.isDark,
    this.firstName,
    this.lastName,
<<<<<<< Updated upstream
    this.userName,
=======
    this.username,
>>>>>>> Stashed changes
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
            children: [_buildAvatar(), _buildStatsAndFollow()],
          ),
        ),

        const SizedBox(height: 16),

<<<<<<< Updated upstream
        // Name, Username, Department, Bio
=======
        // Name, Username, Bio, Department
>>>>>>> Stashed changes
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildName(),
<<<<<<< Updated upstream
              _buildUserName(),
=======
              if (username != null && username!.isNotEmpty) ...[
                const SizedBox(height: 2),
                _buildUsername(),
              ],
              const SizedBox(height: 4),
>>>>>>> Stashed changes
              _buildDepartment(),
              _buildBio(),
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
                GestureDetector(
                  onTap: onFollowersTap,
<<<<<<< Updated upstream
                  behavior: HitTestBehavior.opaque,
                  child: _buildStatItem(followerCount.toString(), 'Takipçi'),
                ),
                const SizedBox(width: 32),
                GestureDetector(
                  onTap: onFollowingTap,
                  behavior: HitTestBehavior.opaque,
=======
                  child: _buildStatItem(followerCount.toString(), 'Takipçi'),
                ),
                const SizedBox(width: 24),
                GestureDetector(
                  onTap: onFollowingTap,
>>>>>>> Stashed changes
                  child: _buildStatItem(followingCount.toString(), 'Takip'),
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
<<<<<<< Updated upstream
    if (isOwnProfile) {
      return const SizedBox(height: 40);
    }
=======
    if (isOwnProfile) return const SizedBox.shrink();
>>>>>>> Stashed changes

    final bool isFollowing = followStatus == 2;
    final bool isPending = followStatus == 1;
    final bool showLightButton = isFollowing || isPending;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: ElevatedButton(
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
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.lightSubtle),
              )
            : Text(
<<<<<<< Updated upstream
                isFollowing ? 'Takiptesin' : (isPending ? 'İstek Gönderildi' : 'Takip Et'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
=======
                isFollowing
                    ? 'Takiptesin'
                    : (isPending ? 'İstek Gönderildi' : 'Takip Et'),
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
>>>>>>> Stashed changes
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

  Widget _buildName() {
<<<<<<< Updated upstream
    final String fullName = (firstName != null && lastName != null && firstName!.isNotEmpty) 
        ? '$firstName $lastName' 
        : (firstName ?? 'İsim Soyisim');
=======
    final String fullName =
        (firstName != null && lastName != null && firstName!.isNotEmpty)
            ? '$firstName $lastName'
            : (firstName ?? '');
>>>>>>> Stashed changes

    return Text(
      fullName,
      style: TextStyle(
<<<<<<< Updated upstream
        fontSize: 26,
        fontWeight: FontWeight.w900,
        color: isDark ? AppColors.white : AppColors.lightHeading,
        letterSpacing: -1.0,
        height: 1.1,
      ),
      maxLines: 2,
=======
        fontSize: 24,
        fontWeight: FontWeight.w900,
        color: isDark ? AppColors.n0 : AppColors.lightHeading,
        letterSpacing: -0.8,
      ),
      maxLines: 1,
>>>>>>> Stashed changes
      overflow: TextOverflow.ellipsis,
    );
  }

<<<<<<< Updated upstream
  Widget _buildUserName() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        userName != null ? '@$userName' : '',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.lightSubtle,
        ),
=======
  Widget _buildUsername() {
    return Text(
      '@$username',
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.lightSubtle,
>>>>>>> Stashed changes
      ),
    );
  }

  Widget _buildDepartment() {
<<<<<<< Updated upstream
    if (departmentName == null || departmentName!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Icon(
            Icons.school_outlined,
            size: 14,
            color: AppColors.brandPrimary.withOpacity(0.7),
          ),
          const SizedBox(width: 6),
          Text(
            departmentName!,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.lightSubtle,
            ),
          ),
        ],
=======
    if (departmentName == null || departmentName!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Text(
      departmentName!,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.lightPrimary,
>>>>>>> Stashed changes
      ),
    );
  }

  Widget _buildBio() {
    if (bio == null || bio!.isEmpty) return const SizedBox.shrink();
<<<<<<< Updated upstream
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Text(
        bio!,
        style: TextStyle(
          fontSize: 15,
          color: isDark ? AppColors.white70 : AppColors.lightHeading.withOpacity(0.8),
          height: 1.5,
        ),
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
=======
    return Text(
      bio!,
      style: TextStyle(
        fontSize: 14.5,
        color:
            isDark ? AppColors.n0.withOpacity(0.7) : AppColors.lightBody,
        height: 1.5,
        fontWeight: FontWeight.w500,
>>>>>>> Stashed changes
      ),
    );
  }
}

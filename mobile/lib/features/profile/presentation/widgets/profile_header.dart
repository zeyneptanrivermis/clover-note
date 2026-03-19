import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/badge_chip.dart';

class ProfileHeader extends StatelessWidget {
  final bool isDark;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final String? bio;
  final String? departmentName;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onSettingsTap;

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
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 46,
              backgroundColor: AppColors.lightSurface, // slate-100
              backgroundImage: (avatarUrl != null && avatarUrl!.isNotEmpty)
                  ? NetworkImage(avatarUrl!)
                  : null,
              child: (avatarUrl == null || avatarUrl!.isEmpty)
                  ? const Icon(Icons.person, size: 40, color: Colors.grey)
                  : null,
            ),
          ),
          Positioned(
            bottom: 6,
            right: 6,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.success, // primary green
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: const Icon(Icons.camera_alt, size: 12, color: Colors.white),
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
                _buildStatItem('0', 'Followers'),
                const SizedBox(width: 16),
                _buildStatItem('0', 'Notes'),
                const SizedBox(width: 16),
                _buildStatItem('0', 'Likes'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkSurface, 
              foregroundColor: Colors.white,
              elevation: 4,
              shadowColor: AppColors.darkSurface.withOpacity(0.3),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Text(
              'Follow',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
        ],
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
            color: isDark ? Colors.white : AppColors.lightHeading,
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
              color: isDark ? Colors.white : AppColors.lightHeading,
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
        color: AppColors.lightPrimary, // Using the teal/green brand color
      ),
    );
  }

  Widget _buildBio() {
    return Text(
      bio ?? 'PhD Candidate focusing on Algebraic Topology. Sharing my weekly lecture notes and research summaries.',
      style: TextStyle(
        fontSize: 14.5,
        color: isDark
            ? Colors.white.withOpacity(0.7)
            : AppColors.lightBody, // slate-600
        height: 1.5,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildBadgeChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: const [
        BadgeChip(
          label: 'TOP CONTRIBUTOR',
          bgColor: Color(0xFFE8ECE8), 
          textColor: AppColors.lightPrimary,
          borderColor: Colors.transparent,
        ),
        BadgeChip(
          label: 'RESEARCHER',
          bgColor: Color(0xFFF1F5F1), 
          textColor: AppColors.lightSubtle, 
          borderColor: Colors.transparent,
        ),
      ],
    );
  }
}

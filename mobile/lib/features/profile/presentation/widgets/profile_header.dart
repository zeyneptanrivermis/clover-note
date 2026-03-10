import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/badge_chip.dart';

class ProfileHeader extends StatelessWidget {
  final bool isDark;
  final String? firstName;
  final String? lastName;

  const ProfileHeader({
    super.key, 
    required this.isDark,
    this.firstName,
    this.lastName,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const CircleAvatar(
            radius: 46,
            backgroundColor: AppColors.lightSurface, // slate-100
            backgroundImage: NetworkImage(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBWIuxplhesC19wbj1z44tQLRPKW5NyVbmab_LhaVEAtzj73h20JX5LBHAKk27KsAXV1Uy89oYDbyJxg-xw1auYqVSEjbW9GW-CudfwN1V1aWOsBP3sP2vO9mfkJccRqUNNZv2jddFPhsyiMBarqT_wLmNZPEMFy5LjiPylaMeTtge1nsSokNPTtIdRTec_IOhuB9OjHCnIv_bit9_Qr5odb91juN_QBv9VqLxEkzrLuJEo3fjBiBYJPIdReo0Mllum0J67vCUuRGA5',
            ),
          ),
        ),
        Positioned(
          bottom: 6,
          right: 6,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.success, // primary green
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsAndFollow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          children: [
            _buildStatItem('2.4k', 'Followers'),
            const SizedBox(width: 20),
            _buildStatItem('142', 'Notes'),
            const SizedBox(width: 20),
            _buildStatItem('8.9k', 'Likes'),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.lightPrimary,
            foregroundColor: Colors.white,
            elevation: 10,
            shadowColor: AppColors.lightPrimary.withOpacity(0.4),
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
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
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : AppColors.lightHeading, // slate-900
          ),
        ),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.lightSubtle, // slate-400
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildNameAndVerified() {
    final String fullName = (firstName != null && lastName != null && firstName!.isNotEmpty) 
        ? '$firstName $lastName' 
        : 'Sarah Mitchell';

    return Row(
      children: [
        Text(
          fullName,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : AppColors.lightHeading, // slate-900
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.verified, color: AppColors.lightPrimary, size: 22),
      ],
    );
  }

  Widget _buildDepartment() {
    return Text(
      'Department of Mathematics',
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.lightPrimary,
      ),
    );
  }

  Widget _buildBio() {
    return Text(
      'PhD Candidate focusing on Algebraic Topology. Sharing my weekly lecture notes and research summaries.',
      style: TextStyle(
        fontSize: 14,
        color: isDark
            ? AppColors.lightSubtle
            : AppColors.lightSubtle, // slate-400 / slate-500
        height: 1.6,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildBadgeChips() {
    return Row(
      children: const [
        BadgeChip(
          label: 'TOP CONTRIBUTOR',
          bgColor: Color(0xFFE8ECE8), // Using a lighter variant of darkHeading or similar
          textColor: AppColors.lightPrimary,
          borderColor: AppColors.lightBorder,
        ),
        SizedBox(width: 8),
        BadgeChip(
          label: 'RESEARCHER',
          bgColor: AppColors.lightSurface, // slate-100
          textColor: AppColors.lightBody, // slate-600
          borderColor: Colors.transparent,
        ),
      ],
    );
  }
}

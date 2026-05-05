import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../pages/community_story_viewer_page.dart';

class CommunityHeader extends StatelessWidget {
  final String name;
  final String? image;
  final String? coverImage;
  final String? storyUrl;
  final bool isVerified;
  final String memberCount;
  final String visibility;
  final String description;
  final bool isJoined;
  final bool showMoreButton;
  final VoidCallback onBack;
  final VoidCallback onMore;
  final VoidCallback onJoinTap;

  const CommunityHeader({
    super.key,
    required this.name,
    this.image,
    this.coverImage,
    this.storyUrl,
    this.isVerified = true,
    this.memberCount = '0 Üye',
    this.visibility = 'Açık Grup',
    required this.description,
    this.isJoined = true,
    this.showMoreButton = true,
    required this.onBack,
    required this.onMore,
    required this.onJoinTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final topPadding = MediaQuery.of(context).padding.top;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cover Image & Floating Buttons
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 200 + topPadding,
              width: double.infinity,
              padding: EdgeInsets.only(top: topPadding), // Added padding for status bar
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface, // Fallback color
                image: DecorationImage(
                  image: NetworkImage(
                    (coverImage?.isEmpty ?? true)
                        ? 'https://images.unsplash.com/photo-1614850523296-e8c041df4200?q=80&w=2070&auto=format&fit=crop'
                        : coverImage!,
                  ),
                  fit: BoxFit.cover,
                  onError: (exception, stackTrace) {},
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.black.withOpacity(0.3),
                      AppColors.transparent,
                      AppColors.black.withOpacity(0.5),
                    ],
                  ),
                ),
              ),
            ),
            
            // Back Button
            Positioned(
              top: topPadding + 8,
              left: 16,
              child: _buildCircularButton(
                icon: Icons.arrow_back,
                onPressed: onBack,
              ),
            ),
            
            // More Button
            if (showMoreButton)
              Positioned(
                top: topPadding + 8,
                right: 16,
                child: _buildCircularButton(
                  icon: Icons.more_vert,
                  onPressed: onMore,
                ),
              ),
            
            // Overlapping Avatar
                Positioned(
                  top: topPadding + 140,
                  left: 24,
                  child: GestureDetector(
                    onTap: (storyUrl?.isNotEmpty ?? false)
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CommunityStoryViewerPage(
                                  storyUrl: storyUrl!,
                                  communityName: name,
                                  communityAvatarUrl: image,
                                ),
                              ),
                            )
                        : null,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: (storyUrl?.isNotEmpty ?? false)
                            ? const LinearGradient(
                                colors: [Color(0xFF833AB4), Color(0xFFFD1D1D), Color(0xFFFCB045)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: (storyUrl?.isNotEmpty ?? false)
                            ? null
                            : (isDark ? AppColors.darkBackground : AppColors.white),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Container(
                        padding: EdgeInsets.all((storyUrl?.isNotEmpty ?? false) ? 2 : 1),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkBackground : AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            ClipOval(
                              clipBehavior: Clip.antiAlias,
                              child: CircleAvatar(
                                radius: 40,
                                backgroundColor: isDark ? AppColors.white10 : AppColors.black.withOpacity(0.05),
                                child: Image.network(
                                  (image?.isEmpty ?? true)
                                      ? 'https://images.unsplash.com/photo-1541339907198-e08759dfc3ef?q=80&w=2070&auto=format&fit=crop'
                                      : image!,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      Icons.group,
                                      size: 40,
                                      color: isDark ? AppColors.white38 : AppColors.black38,
                                    );
                                  },
                                ),
                              ),
                            ),
                            if (isVerified)
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.indigo,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: isDark ? AppColors.darkBackground : AppColors.white, width: 2),
                                ),
                                child: const Icon(
                                  Icons.check,
                                  color: AppColors.white,
                                  size: 14,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        
        const SizedBox(height: 16),
        
        // Header Content
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Join Button Row
              Align(
                alignment: Alignment.centerRight,
                child: _buildJoinButton(isDark),
              ),
              
              const SizedBox(height: 8),
              
              // Name
              Text(
                name,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.white : AppColors.lightHeading,
                ),
              ),
              
              const SizedBox(height: 4),
              
              // Info Row
              Row(
                children: [
                  _infoItem(Icons.group_outlined, memberCount),
                  const SizedBox(width: 12),
                  _infoItem(
                    visibility.toLowerCase().contains('private') || visibility.toLowerCase().contains('özel')
                        ? Icons.lock_outline
                        : Icons.public_outlined,
                    visibility,
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Description
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.darkBody : AppColors.lightBody,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCircularButton({required IconData icon, required VoidCallback onPressed}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.black.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.white, size: 20),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildJoinButton(bool isDark) {
    return InkWell(
      onTap: onJoinTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isJoined ? Icons.check_circle : Icons.add_circle_outline,
              size: 18,
              color: isJoined ? Colors.indigo : Colors.grey,
            ),
            const SizedBox(width: 8),
            Text(
              isJoined ? 'Katıldın' : 'Katıl',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}










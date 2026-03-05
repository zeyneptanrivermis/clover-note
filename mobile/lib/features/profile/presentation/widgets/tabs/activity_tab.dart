import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class ActivityTab extends StatefulWidget {
  final bool isDark;

  const ActivityTab({super.key, required this.isDark});

  @override
  State<ActivityTab> createState() => _ActivityTabState();
}

class _ActivityTabState extends State<ActivityTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = widget.isDark;
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Column(
        children: [
          Stack(
            children: [
              Positioned(
                left: 19,
                top: 24,
                bottom: 24,
                child: Container(
                  width: 2,
                  color: widget.isDark
                      ? Colors.white.withOpacity(0.05)
                      : AppColors.lightSurface, // slate-100
                ),
              ),
              Column(
                children: [
                  _buildTimelineItem(
                    icon: Icons.description,
                    iconColor: AppColors.lightPrimary,
                    bgColor: const Color(0xFFEEF2FF), // indigo-50
                    title: 'Uploaded new note',
                    subtitle: '"Homology Groups in Data Science"',
                    time: '2 hours ago',
                  ),
                  _buildTimelineItem(
                    icon: Icons.stars,
                    iconColor: Colors.orange,
                    bgColor: const Color(0xFFFFF7ED), // orange-50
                    title: 'Received badge',
                    subtitle: 'Top Contributor of the Month',
                    time: 'Yesterday',
                  ),
                  _buildTimelineItem(
                    icon: Icons.group_add,
                    iconColor: AppColors.success, // emerald-500
                    bgColor: const Color(0xFFECFDF5), // emerald-50
                    title: 'Joined community',
                    subtitle: 'Advanced Topology Research Circle',
                    time: '3 days ago',
                  ),
                  _buildTimelineItem(
                    icon: Icons.favorite,
                    iconColor: Colors.pink,
                    bgColor: const Color(0xFFFFF1F2), // rose-50
                    title: 'Favorited a note',
                    subtitle: '"Differential Geometry Essentials"',
                    time: 'Oct 24',
                  ),
                  _buildTimelineItem(
                    icon: Icons.description,
                    iconColor: AppColors.lightPrimary,
                    bgColor: const Color(0xFFEEF2FF), // indigo-50
                    title: 'Uploaded new note',
                    subtitle: '"Introduction to simplicial complexes"',
                    time: 'Oct 21',
                    isLast: true,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required String time,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: widget.isDark ? iconColor.withOpacity(0.1) : bgColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: widget.isDark
                        ? Colors.white
                        : AppColors.lightHeading, // slate-900
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: widget.isDark
                        ? AppColors.lightSubtle
                        : const Color(0xFF475569), // slate-600
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  time.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightSubtle, // slate-400
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

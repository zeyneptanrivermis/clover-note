import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/services/activity_service.dart';

class ActivityTab extends StatefulWidget {
  final bool isDark;

  const ActivityTab({super.key, required this.isDark});

  @override
  State<ActivityTab> createState() => _ActivityTabState();
}

class _ActivityTabState extends State<ActivityTab>
    with AutomaticKeepAliveClientMixin {
  final ActivityService _activityService = ActivityService();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _activityService.addListener(_handleUpdate);
  }

  @override
  void dispose() {
    _activityService.removeListener(_handleUpdate);
    super.dispose();
  }

  void _handleUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final activities = _activityService.activities;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Column(
        children: [
          if (activities.isEmpty)
            _buildEmptyState()
          else
            Stack(
              children: [
                Positioned(
                  left: 19,
                  top: 24,
                  bottom: 24,
                  child: Container(
                    width: 2,
                    color: widget.isDark
                        ? AppColors.white.withOpacity(0.05)
                        : AppColors.lightSurface,
                  ),
                ),
                Column(
                  children: List.generate(activities.length, (index) {
                    final activity = activities[index];
                    return _buildTimelineItem(
                      icon: activity.icon,
                      iconColor: activity.iconColor,
                      bgColor: activity.bgColor,
                      title: activity.title,
                      subtitle: activity.subtitle,
                      time: activity.time,
                      isLast: index == activities.length - 1,
                    );
                  }),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(
            Icons.history_toggle_off_rounded,
            size: 64,
            color: widget.isDark ? AppColors.darkSubtle.withOpacity(0.3) : AppColors.lightSubtle.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'HenÃ¼z bir aktivite yok',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: widget.isDark ? AppColors.white.withOpacity(0.5) : AppColors.lightHeading.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Not paylaÅŸmaya veya topluluklara katÄ±lmaya baÅŸladÄ±ÄŸÄ±nda buralar ÅŸenlenecek.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: widget.isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
            ),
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
              border: Border.all(color: AppColors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withOpacity(0.03),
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
                    color: widget.isDark ? AppColors.white : AppColors.lightHeading,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: widget.isDark ? AppColors.lightSubtle : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  time.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightSubtle,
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










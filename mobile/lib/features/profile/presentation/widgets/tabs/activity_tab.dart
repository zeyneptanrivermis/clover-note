import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/models/activity_model.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/profile/presentation/providers/activity_provider.dart';

class ActivityTab extends ConsumerWidget {
  final bool isDark;
  /// Başka birinin profili görüntüleniyorsa dolu olur; null ise kendi profilimiz.
  final String? userId;

  const ActivityTab({super.key, required this.isDark, this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = userId != null
        ? userActivityProvider(userId!)
        : myActivityProvider;

    final async = ref.watch(provider);

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary)),
      error: (_, __) => _buildEmpty(),
      data: (activities) => activities.isEmpty
          ? _buildEmpty()
          : _buildTimeline(activities),
    );
  }

  Widget _buildTimeline(List<ActivityModel> activities) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Stack(
        children: [
          Positioned(
            left: 19,
            top: 24,
            bottom: 24,
            child: Container(
              width: 2,
              color: isDark
                  ? AppColors.white.withOpacity(0.05)
                  : AppColors.lightSurface,
            ),
          ),
          Column(
            children: List.generate(activities.length, (index) {
              final a = activities[index];
              return _buildTimelineItem(
                icon: a.icon,
                iconColor: a.iconColor,
                bgColor: a.bgColor,
                title: a.title,
                subtitle: a.subtitle,
                time: a.time,
                isLast: index == activities.length - 1,
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 18),
      child: Column(
        children: [
          Icon(
            Icons.history_toggle_off_rounded,
            size: 64,
            color: isDark
                ? AppColors.darkSubtle.withOpacity(0.3)
                : AppColors.lightSubtle.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Henüz bir aktivite yok',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppColors.white.withOpacity(0.5)
                  : AppColors.lightHeading.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Not paylaşmaya veya topluluklara katılmaya başladığında buralar şenlenecek.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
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
              color: isDark ? iconColor.withOpacity(0.1) : bgColor,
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
                    color: isDark ? AppColors.white : AppColors.lightHeading,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.lightSubtle : const Color(0xFF475569),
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

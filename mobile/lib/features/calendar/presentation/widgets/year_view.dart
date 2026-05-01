import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/profile/data/models/streak_model.dart';
import 'package:mobile/features/profile/data/repositories/profile_repository.dart';
import '../pages/wrapped_story_page.dart';

class YearView extends StatefulWidget {
  final bool isDark;
  const YearView({super.key, required this.isDark});

  @override
  State<YearView> createState() => _YearViewState();
}

class _YearViewState extends State<YearView> with AutomaticKeepAliveClientMixin {
  final ProfileRepository _profileRepository = ProfileRepository();
  StreakModel? _streak;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadStreak();
  }

  Future<void> _loadStreak() async {
    final data = await _profileRepository.getStreak(days: 365);
    if (mounted) setState(() => _streak = data);
  }

  int get _bestStreak => _streak?.bestStreak ?? 0;

  int get _yearNoteCount {
    if (_streak == null) return 0;
    final now = DateTime.now();
    return _streak!.history
        .where((d) => d.date.year == now.year)
        .fold(0, (sum, d) => sum + d.noteCount);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YILLIK ÖZET',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: AppColors.lightSubtle,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  icon: Icons.description_rounded,
                  value: '$_yearNoteCount',
                  label: 'Paylaşılan Notlar',
                  iconColor: AppColors.lightPrimary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  icon: Icons.local_fire_department_rounded,
                  value: '${_bestStreak}g',
                  label: 'En Uzun Seri',
                  iconColor: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          _buildWrappedBanner(context),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildWrappedBanner(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const WrappedStoryPage()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: widget.isDark
                ? [AppColors.darkPrimary, const Color(0xFF2C432C)]
                : [AppColors.lightPrimary, const Color(0xFFa2d1a2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.isDark
                  ? AppColors.black.withOpacity(0.3)
                  : AppColors.lightPrimary.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: AppColors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2025 Wrapped',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Geçen yılki akademik özetini gör!',
                    style: TextStyle(
                      color: AppColors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.white, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String value,
    required String label,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.white.withOpacity(0.03) : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: widget.isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: 12),
          _streak == null
              ? SizedBox(
                  height: 28,
                  width: 40,
                  child: LinearProgressIndicator(
                    borderRadius: BorderRadius.circular(4),
                    color: iconColor.withOpacity(0.4),
                    backgroundColor: iconColor.withOpacity(0.1),
                  ),
                )
              : Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? AppColors.white : AppColors.lightHeading,
                  ),
                ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.lightSubtle,
            ),
          ),
        ],
      ),
    );
  }
}

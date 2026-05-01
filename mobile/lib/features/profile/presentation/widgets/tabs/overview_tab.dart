import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/auth/data/models/enum_model.dart';
import 'package:mobile/features/profile/data/models/streak_model.dart';

class OverviewTab extends ConsumerStatefulWidget {
  final bool isDark;
  final List<int> interests;
  final List<String> interestNames;
  final List<EnumModel> allInterests;
  final bool showStreak;
  final StreakModel? streakData;

  const OverviewTab({
    super.key,
    required this.isDark,
    this.interests = const [],
    this.interestNames = const [],
    this.allInterests = const [],
    this.showStreak = true,
    this.streakData,
  });

  @override
  ConsumerState<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends ConsumerState<OverviewTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  static const _dayLabels = ['PAZ', 'PZT', 'SAL', 'ÇAR', 'PER', 'CUM', 'CMT'];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.showStreak) ...[
            _buildSectionHeader('KATKI SERİSİ'),
            const SizedBox(height: 16),
            _buildStreakCard(),
            const SizedBox(height: 32),
          ],

          _buildSectionHeader('İLGİ ALANLARI'),
          const SizedBox(height: 16),
          if (widget.interests.isNotEmpty || widget.interestNames.isNotEmpty)
            Builder(
              builder: (context) {
                final Set<String> uniqueInterests = {};

                for (final id in widget.interests) {
                  final interest = widget.allInterests.firstWhere(
                    (e) => e.id == id,
                    orElse: () => EnumModel(id: id, name: 'Unknown ($id)'),
                  );
                  uniqueInterests.add(interest.name);
                }

                for (final name in widget.interestNames) {
                  uniqueInterests.add(name);
                }

                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: uniqueInterests.map((name) => _buildInterestChip(name)).toList(),
                );
              },
            )
          else
            Text(
              'Henüz ilgi alanı eklenmemiş.',
              style: TextStyle(
                fontSize: 13,
                color: widget.isDark
                    ? AppColors.white.withOpacity(0.6)
                    : AppColors.darkSurface.withOpacity(0.5),
                fontStyle: FontStyle.italic,
              ),
            ),

          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: widget.isDark
            ? AppColors.white.withOpacity(0.7)
            : AppColors.darkSurface.withOpacity(0.6),
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildStreakCard() {
    final isDark = widget.isDark;
    final streak = widget.streakData;
    final currentStreak = streak?.currentStreak ?? 0;
    final bestStreak = streak?.bestStreak ?? 0;
    final last7 = streak?.lastSevenDays ?? [];

    final maxCount = last7.isEmpty ? 1 : last7.map((d) => d.count).reduce(max).clamp(1, 999);

    final today = DateTime.now();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(currentStreak > 0 ? 0.15 : 0.07),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.local_fire_department,
                  color: currentStreak > 0 ? Colors.orange : Colors.orange.withOpacity(0.4),
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$currentStreak Gün',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: isDark ? AppColors.white : AppColors.darkSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    'Mevcut Seri',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppColors.white.withOpacity(0.7) : AppColors.darkSurface.withOpacity(0.6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'EN İYİ: $bestStreak',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Colors.orange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          last7.isEmpty
              ? _buildEmptyBars()
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) {
                    final dayData = i < last7.length ? last7[i] : null;
                    final progress = dayData != null ? (dayData.count / maxCount).clamp(0.0, 1.0) : 0.0;
                    final date = dayData?.date ?? today.subtract(Duration(days: 6 - i));
                    final isToday = date.year == today.year &&
                        date.month == today.month &&
                        date.day == today.day;
                    final label = _dayLabels[date.weekday % 7];
                    return _buildStreakDay(label, progress, isToday: isToday, count: dayData?.count ?? 0);
                  }),
                ),
        ],
      ),
    );
  }

  Widget _buildEmptyBars() {
    final today = DateTime.now();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final date = today.subtract(Duration(days: 6 - i));
        final isToday = i == 6;
        final label = _dayLabels[date.weekday % 7];
        return _buildStreakDay(label, 0.0, isToday: isToday, count: 0);
      }),
    );
  }

  Widget _buildStreakDay(String day, double progress, {bool isToday = false, int count = 0}) {
    final hasActivity = count > 0;
    return Tooltip(
      message: hasActivity ? '$count katkı' : 'Katkı yok',
      child: Column(
        children: [
          Container(
            height: 64,
            width: 34,
            decoration: BoxDecoration(
              color: widget.isDark
                  ? AppColors.white.withOpacity(0.05)
                  : AppColors.n200.withOpacity(0.4),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: progress.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: hasActivity
                      ? (isToday ? Colors.orange : Colors.orange.withOpacity(0.4))
                      : (isToday
                          ? AppColors.darkSurface.withOpacity(0.1)
                          : Colors.transparent),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: (isToday && hasActivity)
                      ? [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            day,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isToday ? FontWeight.w900 : FontWeight.w700,
              color: isToday 
                  ? (widget.isDark ? AppColors.white : AppColors.darkSurface) 
                  : (widget.isDark ? AppColors.white.withOpacity(0.6) : AppColors.darkSurface.withOpacity(0.5)),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.lightPrimary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.lightPrimary.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.lightPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

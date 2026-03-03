import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class WeekView extends StatelessWidget {
  final bool isDark;
  const WeekView({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day Selector Strip
          _buildDaySelector(),
          const SizedBox(height: 32),

          // Schedule Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Program',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.lightHeading,
                ),
              ),
              const Text(
                '3 Etkinlik',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.lightSubtle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildEventCard(
            title: 'Kalkülüs Vizesi',
            type: 'SINAV',
            color: Colors.red,
            time: '09:00 - 11:30',
            location: 'B Salonu - 2. Kat',
          ),
          const SizedBox(height: 16),
          _buildEventCard(
            title: 'Lab Raporu Teslimi',
            type: 'SON TESLİM',
            color: AppColors.lightPrimary,
            time: 'Son: 14:30',
            subText: 'Biyoloji Portalı',
            isLink: true,
          ),
          const SizedBox(height: 16),
          _buildEventCard(
            title: 'Çalışma Grubu: Fizik',
            type: 'GRUP',
            color: Colors.green,
            time: '16:00 - 18:00',
            location: 'Merkez Kütüphane',
          ),
          const SizedBox(height: 100), // Space for FAB
        ],
      ),
    );
  }

  Widget _buildDaySelector() {
    final days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final dates = ['11', '12', '13', '14', '15', '16', '17'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final isSelected = i == 3; // Thu
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: isSelected ? 16 : 12,
          ),
          decoration: isSelected
              ? BoxDecoration(
                  color: AppColors.lightPrimary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.lightPrimary.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                )
              : null,
          child: Column(
            children: [
              Text(
                days[i].toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? Colors.white.withOpacity(0.7)
                      : AppColors.lightSubtle,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                dates[i],
                style: TextStyle(
                  fontSize: isSelected ? 20 : 18,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? Colors.white
                      : (isDark
                            ? Colors.white.withOpacity(0.7)
                            : const Color(0xFF475569)),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildEventCard({
    required String title,
    required String type,
    required Color color,
    required String time,
    String? location,
    String? subText,
    bool isLink = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.lightHeading,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        type,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule,
                      size: 14,
                      color: AppColors.lightSubtle,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.lightSubtle,
                      ),
                    ),
                  ],
                ),
                if (location != null || subText != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        isLink ? Icons.link : Icons.location_on,
                        size: 14,
                        color: AppColors.lightSubtle,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        location ?? subText!,
                        style: TextStyle(
                          fontSize: 13,
                          color: isLink
                              ? AppColors.lightPrimary
                              : AppColors.lightSubtle,
                          decoration: isLink ? TextDecoration.underline : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

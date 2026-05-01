import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class WeekView extends StatefulWidget {
  final bool isDark;
  const WeekView({super.key, required this.isDark});

  @override
  State<WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends State<WeekView> {
  DateTime selectedDate = DateTime.now();

  List<DateTime> _generateWeek(DateTime date) {

    final startOfWeek =
        date.subtract(Duration(days: date.weekday - 1));

    return List.generate(
      7,
      (i) => startOfWeek.add(Duration(days: i)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weekDates = _generateWeek(DateTime.now());
    final days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final date = weekDates[i];
              final isToday = date.year == DateTime.now().year &&
                  date.month == DateTime.now().month &&
                  date.day == DateTime.now().day;
              final isSelected = date.year == selectedDate.year &&
                  date.month == selectedDate.month &&
                  date.day == selectedDate.day;

              return GestureDetector(
                onTap: () => setState(() => selectedDate = date),
                child: Column(
                  children: [
                    Text(
                      days[date.weekday - 1].toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? AppColors.brandPrimary : AppColors.lightSubtle,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.brandPrimary : Colors.transparent,
                        shape: BoxShape.circle,
                        border: isToday && !isSelected
                            ? Border.all(color: AppColors.brandPrimary, width: 1.5)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          date.day.toString(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? AppColors.white
                                : (widget.isDark ? AppColors.white : AppColors.lightHeading),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 32),
          Text(
            'Program',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: widget.isDark ? AppColors.white : AppColors.lightHeading,
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 40,
                  color: widget.isDark
                      ? AppColors.white.withOpacity(0.2)
                      : AppColors.lightSubtle.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Bu hafta için herhangi bir etkinlik bulunmuyor.',
                  style: TextStyle(
                    fontSize: 14,
                    color: widget.isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}










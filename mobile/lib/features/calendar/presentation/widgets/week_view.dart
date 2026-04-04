import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class WeekView extends StatelessWidget {

  final bool isDark;

  const WeekView({super.key, required this.isDark});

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

    final days = [
      'Pzt','Sal','Ã‡ar','Per','Cum','Cmt','Paz'
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {

              final date = weekDates[i];

              return Column(
                children: [

                  Text(
                    days[date.weekday - 1].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.lightSubtle,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    date.day.toString(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.white
                          : AppColors.lightHeading,
                    ),
                  ),
                ],
              );
            }),
          ),

          const SizedBox(height: 32),

          Text(
            'Program',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.white : AppColors.lightHeading,
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}









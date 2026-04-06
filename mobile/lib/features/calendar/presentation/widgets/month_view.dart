import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class MonthView extends StatefulWidget {
  final bool isDark;
  const MonthView({super.key, required this.isDark});

  @override
  State<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends State<MonthView> {

  DateTime focusedMonth = DateTime.now();
  DateTime? selectedDate;

  List<DateTime> _generateMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final startOffset = firstDay.weekday - 1;
    final startDate = firstDay.subtract(Duration(days: startOffset));

    return List.generate(
      42,
      (index) => startDate.add(Duration(days: index)),
    );
  }

  String _getSelectedDateLabel() {

    final date = selectedDate ?? DateTime.now();

    final weekdays = [
<<<<<<< Updated upstream
      "Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"
=======
      "Pzt","Sal","Çar","Per","Cum","Cmt","Paz"
>>>>>>> Stashed changes
    ];

    return "${weekdays[date.weekday - 1]} ${date.day}";
  }

  Widget _buildMonthHeader() {

    final months = [
<<<<<<< Updated upstream
      "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran",
      "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"
=======
      "Ocak","Åubat","Mart","Nisan","Mayıs","Haziran",
      "Temmuz","Ağustos","Eylül","Ekim","Kasım","Aralık"
>>>>>>> Stashed changes
    ];

    final monthName = months[focusedMonth.month - 1];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [

        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () {
            setState(() {
              focusedMonth = DateTime(
                focusedMonth.year,
                focusedMonth.month - 1,
              );
            });
          },
        ),

        Text(
          "$monthName ${focusedMonth.year}",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: widget.isDark
                ? AppColors.white
                : AppColors.lightHeading,
          ),
        ),

        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () {
            setState(() {
              focusedMonth = DateTime(
                focusedMonth.year,
                focusedMonth.month + 1,
              );
            });
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    final dates = _generateMonth(focusedMonth);
    final today = DateTime.now();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: widget.isDark
                  ? AppColors.white.withOpacity(0.03)
                  : AppColors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: widget.isDark
                    ? AppColors.white.withOpacity(0.05)
                    : AppColors.lightSurface,
              ),
            ),
            child: Column(
              children: [

                _buildMonthHeader(),
                const SizedBox(height: 16),
                _buildWeekdayLabels(),
                const SizedBox(height: 16),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),

                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 8,
                  ),

                  itemCount: dates.length,

                  itemBuilder: (context, index) {

                    final date = dates[index];

                    final isCurrentMonth =
                        date.month == focusedMonth.month;

                    final isToday =
                        date.year == today.year &&
                        date.month == today.month &&
                        date.day == today.day;

                    final isSelected =
                        selectedDate != null &&
                        date.year == selectedDate!.year &&
                        date.month == selectedDate!.month &&
                        date.day == selectedDate!.day;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDate = date;
                        });
                      },
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 40,

                          decoration: isSelected
                              ? BoxDecoration(
                                  color: AppColors.lightPrimary,
                                  borderRadius: BorderRadius.circular(12),
                                )
                              : isToday
                                  ? BoxDecoration(
                                      border: Border.all(
                                        color: AppColors.lightPrimary,
                                        width: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    )
                                  : null,

                          child: Center(
                            child: Text(
                              date.day.toString(),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,

                                color: isSelected
                                    ? AppColors.white
                                    : (!isCurrentMonth
                                        ? const Color(0xFFCBD5E1)
                                        : (widget.isDark
                                            ? AppColors.white
                                            : AppColors.lightHeading)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

              Text(
                "${_getSelectedDateLabel()} Etkinlikleri",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: widget.isDark
                      ? AppColors.white
                      : AppColors.lightHeading,
                ),
              ),

<<<<<<< Updated upstream
          const SizedBox(height: 16),


          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Bugün için planlanmış bir etkinlik bulunmuyor.',
              style: TextStyle(
                color: AppColors.lightSubtle,
                fontSize: 14,
              ),
=======
          const SizedBox(height: 24),
          
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.event_busy_rounded,
                  size: 48,
                  color: widget.isDark ? AppColors.white.withOpacity(0.2) : AppColors.lightSubtle.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Bu gün için kayıtlı bir etkinlik bulunmuyor.',
                  style: TextStyle(
                    fontSize: 14,
                    color: widget.isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
>>>>>>> Stashed changes
            ),
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildWeekdayLabels() {

<<<<<<< Updated upstream
    final weekdays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
=======
    final weekdays = ['Pzt','Sal','Çar','Per','Cum','Cmt','Paz'];
>>>>>>> Stashed changes

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: weekdays
          .map(
            (d) => Expanded(
              child: Center(
                child: Text(
                  d.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lightSubtle,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildAgendaItem({
    required String title,
    required String type,
    required Color color,
    required String time,
  }) {

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: widget.isDark
            ? AppColors.white.withOpacity(0.03)
            : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
      ),

      child: Row(
        children: [

          Container(
            width: 4,
            height: 40,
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
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark
                            ? AppColors.white
                            : AppColors.lightHeading,
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        type,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                Row(
                  children: [
                    const Icon(
                      Icons.schedule,
                      size: 12,
                      color: AppColors.lightSubtle,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.lightSubtle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}











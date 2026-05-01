import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../widgets/week_view.dart';
import '../widgets/month_view.dart';
import '../widgets/year_view.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/shared/ui/domain/note/filter_chip_list.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';

class AcademicCalendarPage extends StatefulWidget {
  final bool isSubPage;
  const AcademicCalendarPage({super.key, this.isSubPage = false});

  @override
  State<AcademicCalendarPage> createState() => _AcademicCalendarPageState();
}

class _AcademicCalendarPageState extends State<AcademicCalendarPage> {
  int _viewIndex = 0; // 0: Week, 1: Month, 2: Year

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
          Column(
            children: [
              SliverPageLayout.box(context),
              FilterChipList(
                filters: const ['Hafta', 'Ay', 'Yıl'],
                icons: const [
                  Icons.view_week_rounded,
                  Icons.calendar_month_rounded,
                  Icons.calendar_today_rounded,
                ],
                initialValue: ['Hafta', 'Ay', 'Yıl'][_viewIndex],
                onSelected: (val) {
                  setState(() {
                    _viewIndex = ['Hafta', 'Ay', 'Yıl'].indexOf(val);
                  });
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: widget.isSubPage
                        ? MediaQuery.of(context).padding.bottom + 80
                        : 0,
                  ),
                  child: IndexedStack(
                    index: _viewIndex,
                    children: [
                      WeekView(isDark: isDark),
                      MonthView(isDark: isDark),
                      YearView(isDark: isDark),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (!widget.isSubPage) ...[
            // Floating App Bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: CustomAppBar(
                selectedAction: AppBarAction.calendar,
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                    size: 20,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            // Custom Bottom Nav Bar
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: CustomBottomNavBar(
                currentIndex: -1,
                isHubOpen: false,
                onTap: (index) {
                  if (Navigator.of(context).canPop()) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                  MainWrapper.globalKey.currentState?.switchToTab(index);
                },
                onAddTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                },
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: widget.isSubPage
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 100),
              child: FloatingActionButton(
                onPressed: () {},
                backgroundColor: AppColors.lightPrimary,
                elevation: 10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: const Icon(Icons.add, size: 28, color: AppColors.white),
              ),
            ),
    );
  }

}

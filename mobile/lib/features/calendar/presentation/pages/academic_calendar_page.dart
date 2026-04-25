import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../widgets/week_view.dart';
import '../widgets/month_view.dart';
import '../widgets/year_view.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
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
              // View Toggle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.white.withOpacity(0.05)
                        : AppColors.lightBorder.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      _buildToggleButton(0, 'Hafta', isDark),
                      _buildToggleButton(1, 'Ay', isDark),
                      _buildToggleButton(2, 'Yıl', isDark),
                    ],
                  ),
                ),
              ),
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

  Widget _buildToggleButton(int index, String label, bool isDark) {
    final isSelected = _viewIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _viewIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? AppColors.white.withOpacity(0.1) : AppColors.white)
                : AppColors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected && !isDark
                ? [
                    BoxShadow(
                      color: AppColors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? (isDark ? AppColors.white : AppColors.lightHeading)
                    : AppColors.lightSubtle,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

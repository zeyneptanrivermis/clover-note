import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class CustomTabSwitcher extends StatefulWidget {
  final List<String> tabs;
  final int initialIndex;
  final ValueChanged<int> onTabChanged;

  const CustomTabSwitcher({
    super.key,
    required this.tabs,
    required this.onTabChanged,
    this.initialIndex = 0,
  });

  @override
  State<CustomTabSwitcher> createState() => _CustomTabSwitcherState();
}

class _CustomTabSwitcherState extends State<CustomTabSwitcher> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.bgDarkSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        children: List.generate(widget.tabs.length, (index) {
          final isSelected = _selectedIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedIndex = index;
                });
                widget.onTabChanged(index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.bgDarkPrimary : Colors.transparent, // Or a lighter shade if preferred
                  borderRadius: BorderRadius.circular(8),
                  // Optional: Add shadow/border for selected state like design?
                  // Using simplistic approach matching dark mode
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icons could be passed in, but hardcoding based on context or making generic later
                      if (index == 0) ...[
                         Icon(Icons.description, size: 16, color: isSelected ? AppColors.textPrimary : AppColors.textSecondary),
                         const SizedBox(width: 8),
                      ] else ...[
                         Icon(Icons.bookmark, size: 16, color: isSelected ? AppColors.textPrimary : AppColors.textSecondary),
                         const SizedBox(width: 8),
                      ],
                      Text(
                        widget.tabs[index],
                        style: TextStyle(
                          color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
